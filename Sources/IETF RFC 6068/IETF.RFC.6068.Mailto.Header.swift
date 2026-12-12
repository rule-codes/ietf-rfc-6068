extension IETF.RFC.`6068`.Mailto {

    public struct Header: Sendable {

        public let name: String

        public let value: String

        public init(name: String, value: String) throws(Error) {
            guard !name.isEmpty else {
                throw Error.emptyName(value)
            }
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`6068`.Mailto.Header {

    public static func subject(
        _ value: String
    ) throws(Error) -> Self {
        try Self(name: "subject", value: value)
    }

    public static func body(
        _ value: String
    ) throws(Error) -> Self {
        try Self(name: "body", value: value)
    }

    public static func cc(
        _ value: String
    ) throws(Error) -> Self {
        try Self(name: "cc", value: value)
    }

    public static func bcc(
        _ value: String
    ) throws(Error) -> Self {
        try Self(name: "bcc", value: value)
    }

    public static func to(
        _ value: String
    ) throws(Error) -> Self {
        try Self(name: "to", value: value)
    }

    public static func inReplyTo(
        _ value: String
    ) throws(Error) -> Self {
        try Self(name: "in-reply-to", value: value)
    }
}

extension IETF.RFC.`6068`.Mailto.Header: Hashable {

    public func hash(into hasher: inout Hasher) {
        for byte in name.utf8 { hasher.combine(Self.lowered(byte)) }
        hasher.combine(name.utf8.count)
        hasher.combine(value)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name.utf8.elementsEqual(rhs.name.utf8) { Self.lowered($0) == Self.lowered($1) } && lhs.value == rhs.value
    }
}

extension IETF.RFC.`6068`.Mailto.Header {
    static func lowered(_ byte: UInt8) -> UInt8 {
        byte >= 0x41 && byte <= 0x5A ? byte | 0x20 : byte
    }
}
