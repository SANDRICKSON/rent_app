class ReplyCard {
  final String id;
  final String text;
  final String? imageUrl;
  final bool isRefining;
  final bool isLoadingImage;

  ReplyCard({
    required this.id,
    required this.text,
    this.imageUrl,
    this.isRefining = false,
    this.isLoadingImage = false,
  });

  ReplyCard copyWith({
    String? id,
    String? text,
    String? imageUrl,
    bool? isRefining,
    bool? isLoadingImage,
  }) {
    return ReplyCard(
      id: id ?? this.id,
      text: text ?? this.text,
      imageUrl: imageUrl ?? this.imageUrl,
      isRefining: isRefining ?? this.isRefining,
      isLoadingImage: isLoadingImage ?? this.isLoadingImage,
    );
  }
}
