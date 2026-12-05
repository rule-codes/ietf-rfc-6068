public import IETF_RFC_5322

extension IETF.RFC.`6068` {

    public struct Mailto: Sendable {

        public let to: [IETF.RFC.`5322`.Mailbox]

        public let headers: [Header]

        public init(
            to: [IETF.RFC.`5322`.Mailbox] = [],
            headers: [Header] = []
        ) {
            self.to = to
            self.headers = headers
        }
    }
}

extension IETF.RFC.`6068`.Mailto {

    public var subject: String? {
        headers.first { $0.name.lowercased() == "subject" }?.value
    }

    public var body: String? {
        headers.first { $0.name.lowercased() == "body" }?.value
    }

    public var allTo: [IETF.RFC.`5322`.Mailbox] {
        to + mailboxes(named: "to")
    }

    public var cc: [IETF.RFC.`5322`.Mailbox] {
        mailboxes(named: "cc")
    }

    public var bcc: [IETF.RFC.`5322`.Mailbox] {
        mailboxes(named: "bcc")
    }

    private func mailboxes(named name: String) -> [IETF.RFC.`5322`.Mailbox] {
        headers
            .filter { $0.name.lowercased() == name }
            .flatMap { header in
                header.value.split(separator: ",")
            }
            .compactMap { segment in
                let address =
                    segment
                    .drop { $0 == " " || $0 == "\t" }
                    .reversed()
                    .drop { $0 == " " || $0 == "\t" }
                    .reversed()
                do throws(IETF.RFC.`5322`.Mailbox.Error) {
                    return try IETF.RFC.`5322`.Mailbox(String(address))
                } catch {
                    return nil
                }
            }
    }
}

extension IETF.RFC.`6068`.Mailto: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(to)
        hasher.combine(headers)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.to == rhs.to && lhs.headers == rhs.headers
    }
}
