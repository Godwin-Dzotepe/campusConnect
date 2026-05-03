import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:campusconnect/theme.dart';

class VideoCallScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const VideoCallScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  static const String _appId = String.fromEnvironment('AGORA_APP_ID', defaultValue: '95e8f6dd2b684458addd14f7ee58d0b0');

  RtcEngine? _engine;
  bool _isJoined = false;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isSpeakerOn = true;
  bool _isFrontCamera = true;
  final List<int> _remoteUids = [];
  int _localUid = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initAgora();
  }

  @override
  void dispose() {
    _releaseAgora();
    super.dispose();
  }

  Future<void> _initAgora() async {
    if (kIsWeb) {
      setState(() => _errorMessage = 'Video calls are not supported in the web browser. Use the mobile app.');
      return;
    }

    // Request camera and microphone permissions
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (!cameraStatus.isGranted || !micStatus.isGranted) {
      setState(() => _errorMessage = 'Camera and microphone permissions are required for video calls.');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      _localUid = (user?.uid.hashCode ?? 0).abs() % 999999;

      _engine = createAgoraRtcEngine();
      await _engine!.initialize(const RtcEngineContext(appId: _appId));

      _engine!.registerEventHandler(RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          if (mounted) setState(() => _isJoined = true);
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          if (mounted) setState(() => _remoteUids.add(remoteUid));
        },
        onUserOffline: (connection, remoteUid, reason) {
          if (mounted) setState(() => _remoteUids.remove(remoteUid));
        },
        onError: (code, msg) {
          if (mounted) setState(() => _errorMessage = 'Call error ($code): $msg');
        },
      ));

      await _engine!.enableVideo();
      await _engine!.startPreview();

      await _engine!.joinChannel(
        token: '',
        channelId: widget.groupId,
        uid: _localUid,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Could not start video call: $e');
    }
  }

  Future<void> _releaseAgora() async {
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
  }

  Future<void> _toggleMute() async {
    _isMuted = !_isMuted;
    await _engine?.muteLocalAudioStream(_isMuted);
    setState(() {});
  }

  Future<void> _toggleCamera() async {
    _isCameraOff = !_isCameraOff;
    await _engine?.muteLocalVideoStream(_isCameraOff);
    setState(() {});
  }

  Future<void> _switchCamera() async {
    _isFrontCamera = !_isFrontCamera;
    await _engine?.switchCamera();
    setState(() {});
  }

  Future<void> _toggleSpeaker() async {
    _isSpeakerOn = !_isSpeakerOn;
    await _engine?.setEnableSpeakerphone(_isSpeakerOn);
    setState(() {});
  }

  Future<void> _endCall() async {
    await _releaseAgora();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _errorMessage != null
            ? _buildError()
            : !_isJoined
                ? _buildConnecting()
                : _buildCallView(),
      ),
    );
  }

  Widget _buildConnecting() {
    return Column(
      children: [
        _buildTopBar(),
        const Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(height: 16),
                Text('Connecting to group call...', style: TextStyle(color: Colors.white70, fontSize: 15)),
                SizedBox(height: 8),
                Text('Make sure your Agora project is in Testing mode.', style: TextStyle(color: Colors.white38, fontSize: 12)),
              ],
            ),
          ),
        ),
        _buildControls(),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off_rounded, color: Colors.white38, size: 72),
            const SizedBox(height: 20),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!.contains('token') || _errorMessage!.contains('Token')
                  ? 'Make sure your Agora project is in "Testing mode" or provide a valid token.'
                  : 'Check your internet connection and camera/mic permissions.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Go Back'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _errorMessage = null);
                    _initAgora();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallView() {
    return Stack(
      children: [
        // Remote video (full screen) or waiting placeholder
        _remoteUids.isEmpty ? _buildWaitingPlaceholder() : _buildRemoteVideo(_remoteUids.first),

        // Local video PiP (top right)
        Positioned(
          top: 70,
          right: 16,
          child: GestureDetector(
            onTap: _switchCamera,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 100,
                height: 140,
                color: AppTheme.slate900,
                child: _isCameraOff
                    ? const Center(child: Icon(Icons.videocam_off, color: Colors.white38, size: 28))
                    : AgoraVideoView(
                        controller: VideoViewController(
                          rtcEngine: _engine!,
                          canvas: const VideoCanvas(uid: 0),
                        ),
                      ),
              ),
            ),
          ),
        ),

        // Top bar overlay
        Positioned(top: 0, left: 0, right: 0, child: _buildTopBar()),

        // Bottom controls overlay
        Positioned(bottom: 0, left: 0, right: 0, child: _buildControls()),
      ],
    );
  }

  Widget _buildWaitingPlaceholder() {
    return Container(
      color: AppTheme.slate950,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.groups_rounded, color: Colors.white24, size: 96),
            SizedBox(height: 16),
            Text('Waiting for others to join...', style: TextStyle(color: Colors.white54, fontSize: 16)),
            SizedBox(height: 8),
            Text('Share the group link to invite members.', style: TextStyle(color: Colors.white30, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoteVideo(int uid) {
    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: _engine!,
        canvas: VideoCanvas(uid: uid),
        connection: RtcConnection(channelId: widget.groupId),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.black.withValues(alpha: 0.65), Colors.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: _endCall,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.groupName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                ),
                Text(
                  _isJoined ? 'Live' : 'Connecting...',
                  style: TextStyle(
                    color: _isJoined ? Colors.greenAccent : Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (_remoteUids.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 7, color: Colors.greenAccent),
                  const SizedBox(width: 6),
                  Text(
                    '${_remoteUids.length + 1} in call',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildCtrlBtn(
            icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            label: _isMuted ? 'Unmute' : 'Mute',
            active: _isMuted,
            onTap: _toggleMute,
          ),
          _buildCtrlBtn(
            icon: _isCameraOff ? Icons.videocam_off_rounded : Icons.videocam_rounded,
            label: _isCameraOff ? 'Cam Off' : 'Camera',
            active: _isCameraOff,
            onTap: _toggleCamera,
          ),
          // End call — larger red button
          GestureDetector(
            onTap: _endCall,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 6),
                const Text('End', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          _buildCtrlBtn(
            icon: _isFrontCamera ? Icons.flip_camera_ios_rounded : Icons.flip_camera_android_rounded,
            label: 'Flip',
            active: false,
            onTap: _switchCamera,
          ),
          _buildCtrlBtn(
            icon: _isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            label: 'Speaker',
            active: !_isSpeakerOn,
            onTap: _toggleSpeaker,
          ),
        ],
      ),
    );
  }

  Widget _buildCtrlBtn({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: active ? Colors.red.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
        ],
      ),
    );
  }
}
