import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../models/news_model.dart';
import '../widgets/youtube_player_widget.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({Key? key}) : super(key: key);

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<NewsModel> newsList = [];
  int _currentCardIndex = 0;
  double _cardDragPosition = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    loadJson();
  }

  Future<void> loadJson() async {
    final String response =
    await DefaultAssetBundle.of(context).loadString('assets/news.json');
    final data = json.decode(response);
    setState(() {
      newsList =
          (data["news"] as List).map((e) => NewsModel.fromJson(e)).toList();
    });
  }

  void _nextCard() {
    if (_currentCardIndex < newsList.length) {
      setState(() {
        _currentCardIndex++;
        _cardDragPosition = 0;
      });
    }
  }

  void _previousCard() {
    if (_currentCardIndex > 0) {
      setState(() {
        _currentCardIndex--;
        _cardDragPosition = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.newspaper, color: Colors.black),
            const SizedBox(width: 8),
            const Text(
              "All News",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            icon: Icon(MdiIcons.bookmarkMultipleOutline, color: Colors.black),
            onPressed: () {

            },
          ),
        ],
      ),
      body: newsList.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : GestureDetector(
        onVerticalDragStart: (_) {
          setState(() {
            _isDragging = true;
          });
        },
        onVerticalDragUpdate: (details) {
          if ((_currentCardIndex > 0 && details.primaryDelta! > 0) ||
              (_currentCardIndex < newsList.length && details.primaryDelta! < 0)) {
            setState(() {
              _cardDragPosition += details.primaryDelta!;
            });
          }
        },
        onVerticalDragEnd: (details) {
          setState(() {
            _isDragging = false;
          });
          final double swipeVelocity = details.primaryVelocity ?? 0;

          if (swipeVelocity < -800 || _cardDragPosition < -screenSize.height / 4) {
            _nextCard();
          } else if (swipeVelocity > 800 || _cardDragPosition > screenSize.height / 4) {
            _previousCard();
          } else {
            setState(() {
              _cardDragPosition = 0;
            });
          }
        },
        child: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_currentCardIndex >= newsList.length)
                const Center(
                  child: Text(
                    "No More News",
                    style: TextStyle(
                        fontSize: 22,
                        color: Colors.black54,
                        fontWeight: FontWeight.bold),
                  ),
                ),

              ...List.generate(newsList.length, (index) {
                if (index < _currentCardIndex) return const SizedBox.shrink();
                if (index > _currentCardIndex + 1) return const SizedBox.shrink();

                final news = newsList[index];
                final bool isTopCard = (index == _currentCardIndex);
                final bool isNextCard = (index == _currentCardIndex + 1);

                double scale = 0.9;
                double verticalOffset = 0.0;
                double rotationAngle = 0.0;

                if (isTopCard) {
                  verticalOffset = _cardDragPosition;
                  scale = 1.0 - (_cardDragPosition.abs() / screenSize.height).clamp(0.0, 0.1);
                  rotationAngle = (_cardDragPosition / screenSize.width) * 0.2;
                } else if (isNextCard) {
                  scale = 0.9 + (_cardDragPosition.abs() / screenSize.height).clamp(0.0, 0.1);
                }

                return AnimatedContainer(
                  duration: Duration(milliseconds: _isDragging ? 50 : 300),
                  curve: Curves.fastOutSlowIn,
                  transform: Matrix4.identity()
                    ..translate(0.0, verticalOffset)
                    ..scale(scale)
                    ..rotateZ(rotationAngle),
                  alignment: Alignment.center,
                  child: NewsCard(
                    news: news,
                    isActive: isTopCard && _cardDragPosition == 0 && !_isDragging,
                  ),
                );
              }).reversed.toList(),
            ],
          ),
        ),
      ),
    );
  }
}

class NewsCard extends StatefulWidget {
  final NewsModel news;
  final bool isActive;

  const NewsCard({Key? key, required this.news, required this.isActive})
      : super(key: key);

  @override
  State<NewsCard> createState() => _NewsCardState();
}

class _NewsCardState extends State<NewsCard> {
  @override
  Widget build(BuildContext context) {
    Widget mediaWidget;

    if (widget.news.mediaType == "1") {
      mediaWidget = Image.network(
        widget.news.images.first,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 300,
      );
    } else if (widget.news.mediaType == "2") {
      mediaWidget = YoutubePlayerWidget(
        url: widget.news.videoUrl ?? "",
        isActive: widget.isActive,
      );
    } else {
      mediaWidget = CarouselSlider(
        items: widget.news.images
            .map((e) =>
            Image.network(e, fit: BoxFit.cover, width: double.infinity))
            .toList(),
        options: CarouselOptions(
          height: 300,
          viewportFraction: 1.0,
          autoPlay: widget.isActive,
          enlargeCenterPage: false,
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(height: 300, child: mediaWidget),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.news.title,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(widget.news.details,
                          style: const TextStyle(
                              fontSize: 15, color: Colors.black87)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "By ${widget.news.authorName} • ${widget.news.providerName}",
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.black12, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: const Icon(Icons.thumb_up_alt_outlined, color: Colors.grey),
                  onPressed: () { /* TODO: Implement like functionality */ },
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.grey),
                  onPressed: () { /* TODO: Implement share functionality */ },
                ),
                IconButton(
                  icon: Icon(MdiIcons.bookmarkOutline, color: Colors.grey),
                  onPressed: () { /* TODO: Implement bookmark functionality */ },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}