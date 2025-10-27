abstract class DefaultBuilder<BuilderType> {
  BuilderType build();

  List<BuilderType> buildMany(final int count);
}
