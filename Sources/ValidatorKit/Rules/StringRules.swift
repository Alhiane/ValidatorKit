import Foundation

private extension ValidationRule {
    func validateString(_ value: Any?, matching predicate: (String) -> Bool) -> ValidationError? {
        guard let string = value as? String, predicate(string) else {
            return ValidationError(message: message)
        }
        return nil
    }
}

public struct PrefixRule: ValidationRule {
    private let prefix: String
    public let message: String

    public init(prefix: String, message: String? = nil) {
        self.prefix = prefix
        self.message = message ?? ValidationMessage.message(
            for: ValidationMessage.prefixKey, defaultMessage: ValidationMessage.prefix, dynamicValues: [prefix]
        )
    }

    public func validate(_ value: Any?) -> ValidationError? {
        validateString(value) { $0.hasPrefix(prefix) }
    }
}

public struct SuffixRule: ValidationRule {
    private let suffix: String
    public let message: String

    public init(suffix: String, message: String? = nil) {
        self.suffix = suffix
        self.message = message ?? ValidationMessage.message(
            for: ValidationMessage.suffixKey, defaultMessage: ValidationMessage.suffix, dynamicValues: [suffix]
        )
    }

    public func validate(_ value: Any?) -> ValidationError? {
        validateString(value) { $0.hasSuffix(suffix) }
    }
}

/// Uses String.contains(_:), so an empty search string never matches.
public struct ContainsRule: ValidationRule {
    private let substring: String
    public let message: String

    public init(substring: String, message: String? = nil) {
        self.substring = substring
        self.message = message ?? ValidationMessage.message(
            for: ValidationMessage.containsKey, defaultMessage: ValidationMessage.contains, dynamicValues: [substring]
        )
    }

    public func validate(_ value: Any?) -> ValidationError? {
        validateString(value) { $0.contains(substring) }
    }
}

/// Rejects Unicode whitespace, including newlines and non-breaking spaces.
public struct NoWhitespaceRule: ValidationRule {
    public let message: String

    public init(message: String? = nil) {
        self.message = message ?? ValidationMessage.message(
            for: ValidationMessage.noWhitespaceKey, defaultMessage: ValidationMessage.noWhitespace
        )
    }

    public func validate(_ value: Any?) -> ValidationError? {
        validateString(value) { !$0.unicodeScalars.contains(where: \.properties.isWhitespace) }
    }
}

/// Checks every Unicode scalar, including combining marks, against the supplied set.
public struct CharacterSetRule: ValidationRule {
    private let set: CharacterSet
    public let message: String

    public init(set: CharacterSet, message: String? = nil) {
        self.set = set
        self.message = message ?? ValidationMessage.message(
            for: ValidationMessage.characterSetKey, defaultMessage: ValidationMessage.characterSet
        )
    }

    public func validate(_ value: Any?) -> ValidationError? {
        validateString(value) { $0.unicodeScalars.allSatisfy(set.contains) }
    }
}
