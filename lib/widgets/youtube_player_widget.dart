import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YoutubePlayerWidget extends StatefulWidget {
  final String url;
  final bool isActive;

  const YoutubePlayerWidget(
      {Key? key, required this.url, required this.isActive})
      : super(key: key);

  @override
  State<YoutubePlayerWidget> createState() => _YoutubePlayerWidgetState();
}

class _YoutubePlayerWidgetState extends State<YoutubePlayerWidget> {
  late final YoutubePlayerController _controller;
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();
    final videoId = YoutubePlayer.convertUrlToId(widget.url);
    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? '',
      flags: YoutubePlayerFlags(
        autoPlay: widget.isActive,
        mute: false,
        forceHD: false,
        isLive: false,
        controlsVisibleAtStart: false,
        hideControls: true,
      ),
    )..addListener(() {
      if (_isPlayerReady && mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(covariant YoutubePlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (mounted) {
        if (widget.isActive) {
          _controller.play();
        } else {
          _controller.pause();
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url.isEmpty || _controller.initialVideoId.isEmpty) {
      return const Center(
        child:
        Text("Video not available", style: TextStyle(color: Colors.black)),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        GestureDetector(
          onTap: () {
            if (_controller.value.isPlaying) {
              _controller.pause();
            }
          },
          child: YoutubePlayer(
            controller: _controller,
            onReady: () {
              _isPlayerReady = true;
              setState(() {});
            },
          ),
        ),
        if (_isPlayerReady && widget.isActive && !_controller.value.isPlaying)
          GestureDetector(
            onTap: () {
              _controller.play();
            },
            child: Container(
              color: Colors.transparent,
              child: Center(
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.black45,
                  child: const Icon(
                    Icons.play_arrow,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}