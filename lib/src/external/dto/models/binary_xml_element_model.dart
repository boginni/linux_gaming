class BinaryXmlElementModel {
  const BinaryXmlElementModel({
    required this.name,
    required this.attributesByName,
  });

  final String name;

  final Map<String, Object> attributesByName;

  Object? attribute(String attributeName, {int? resourceId}) =>
      attributesByName[attributeName] ?? attributesByName['@$resourceId'];
}
