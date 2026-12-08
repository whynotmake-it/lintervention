import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

bool isFromFlutterOrUi(Element? element) {
  final uri = element?.library?.uri;
  if (uri == null) {
    return false;
  }
  if (uri.isScheme('package') &&
      uri.pathSegments.isNotEmpty &&
      uri.pathSegments.first == 'flutter') {
    return true;
  }
  return uri.isScheme('dart') && uri.path == 'ui';
}

bool isFlutterType(DartType? type, String typeName) {
  if (type is! InterfaceType) {
    return false;
  }
  return type.element.name == typeName && isFromFlutterOrUi(type.element);
}

bool isFlutterTypeIn(DartType? type, Set<String> typeNames) {
  if (type is! InterfaceType) {
    return false;
  }
  return typeNames.contains(type.element.name) &&
      isFromFlutterOrUi(type.element);
}

bool isFlutterStateClass(ClassDeclaration node) {
  final element = node.declaredFragment?.element;
  if (element == null) {
    return false;
  }
  return isSubtypeOf(element.thisType, typeName: 'State');
}

bool isSubtypeOf(DartType? type, {required String typeName}) {
  if (type is! InterfaceType) {
    return false;
  }
  if (type.element.name == typeName && isFromFlutterOrUi(type.element)) {
    return true;
  }
  return type.allSupertypes.any(
    (supertype) =>
        supertype.element.name == typeName &&
        isFromFlutterOrUi(supertype.element),
  );
}

bool isBuildContextType(DartType? type) =>
    isSubtypeOf(type, typeName: 'BuildContext');

bool isDisposableType(DartType? type) {
  if (type is! InterfaceType) {
    return false;
  }
  final element = type.element;
  for (final methodName in const ['dispose', 'close', 'cancel']) {
    final method = element.lookUpMethod(
      name: methodName,
      library: element.library,
    );
    if (method != null &&
        !method.isStatic &&
        method.formalParameters.every((p) => p.isOptional)) {
      return true;
    }
  }
  return false;
}

MethodDeclaration? findMethod(ClassDeclaration node, String name) {
  if (node.body case final BlockClassBody body) {
    for (final member in body.members) {
      if (member is MethodDeclaration && member.name.lexeme == name) {
        return member;
      }
    }
  }
  return null;
}
