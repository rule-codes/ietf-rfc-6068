extension IETF.RFC.`6068`.Mailto {

    public enum Error: Swift::Error, Equatable, CustomStringConvertible {
        case empty
        case missingScheme(_ value: String)
        case invalidEmailAddress(_ value: String)
        case invalidHeader(_ value: String)
        case invalidPercentEncoding(_ value: String)
        case trailingInput(_ value: String)
    }
}

extension IETF.RFC.`6068`.Mailto.Error {
    public var description: String {
        switch self {
        case .empty:
            return "mailto URI cannot be empty"

        case .missingScheme(let value):
            return "mailto URI must start with 'mailto:': '\(value)'"

        case .invalidEmailAddress(let value):
            return "Invalid email address in mailto URI: '\(value)'"

        case .invalidHeader(let value):
            return "Invalid header in mailto URI: '\(value)'"

        case .invalidPercentEncoding(let value):
            return "Invalid percent encoding in mailto URI: '\(value)'"

        case .trailingInput(let value):
            return "Unexpected input after the mailto URI: '\(value)'"
        }
    }
}

extension IETF.RFC.`6068`.Mailto.Error: Swift.Hashable {}
