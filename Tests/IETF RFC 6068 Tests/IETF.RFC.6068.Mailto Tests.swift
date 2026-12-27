import IETF_RFC_3986
import IETF_RFC_5322
import IETF_RFC_6068
import Testing

@Suite
struct `IETF.RFC.6068.Mailto Tests` {

    @Test
    func `a mailto addresses a single mailbox`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(to: [try IETF.RFC.`5322`.Mailbox("chris@example.com")])

        #expect(mailto.to.count == 1)
        #expect(mailto.to.first?.address == "chris@example.com")
        #expect(mailto.headers.isEmpty)
    }

    @Test
    func `a mailto keeps the display name of a recipient`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(to: [try IETF.RFC.`5322`.Mailbox("Jane Doe <jane@example.com>")])

        #expect(mailto.to.first?.displayName == "Jane Doe")
        #expect(mailto.to.first?.address == "jane@example.com")
    }

    @Test
    func `a mailto exposes its subject and body`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(
            to: [try IETF.RFC.`5322`.Mailbox("infobot@example.com")],
            headers: [try .subject("current-issue"), try .body("send current-issue")]
        )

        #expect(mailto.subject == "current-issue")
        #expect(mailto.body == "send current-issue")
    }

    @Test
    func `a mailto without recipients carries only headers`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(headers: [try .subject("Test")])

        #expect(mailto.to.isEmpty)
        #expect(mailto.subject == "Test")
        #expect(mailto.body == nil)
    }

    @Test
    func `header names read case-insensitively`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(headers: [try IETF.RFC.`6068`.Mailto.Header(name: "Subject", value: "Hello")])

        #expect(mailto.subject == "Hello")
    }

    @Test
    func `recipients in a to header join the path recipients`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(
            to: [try IETF.RFC.`5322`.Mailbox("list@example.com")],
            headers: [try .to("admin@example.com")]
        )

        #expect(mailto.allTo.map(\.address) == ["list@example.com", "admin@example.com"])
    }

    @Test
    func `cc and bcc headers read as mailboxes`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(
            headers: [try .cc("manager@example.com"), try .bcc("archive@example.com")]
        )

        #expect(mailto.cc.map(\.address) == ["manager@example.com"])
        #expect(mailto.bcc.map(\.address) == ["archive@example.com"])
    }

    @Test
    func `a cc header that is not a mailbox is left out`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(headers: [try .cc("not a mailbox")])

        #expect(mailto.cc.isEmpty)
    }

    @Test
    func `comma separated cc, bcc and to headers split into mailboxes`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(
            headers: [
                try .cc("a@example.com,b@example.com"),
                try .bcc("c@example.com, d@example.com"),
                try .to("e@example.com,f@example.com"),
            ]
        )

        #expect(mailto.cc.map(\.address) == ["a@example.com", "b@example.com"])
        #expect(mailto.bcc.map(\.address) == ["c@example.com", "d@example.com"])
        #expect(mailto.allTo.map(\.address) == ["e@example.com", "f@example.com"])
    }

    @Test
    func `a cc list drops only the entries that are not mailboxes`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(headers: [try .cc("a@example.com,not a mailbox,b@example.com")])

        #expect(mailto.cc.map(\.address) == ["a@example.com", "b@example.com"])
    }

    @Test
    func `the qchar set allows the some-delims and forbids the header separators`() {
        let qchar = IETF.RFC.`6068`.ByteSet.qchar

        #expect(qchar.contains(UInt8(ascii: "!")))
        #expect(qchar.contains(UInt8(ascii: "@")))
        #expect(qchar.contains(UInt8(ascii: "~")))
        #expect(!qchar.contains(UInt8(ascii: "&")))
        #expect(!qchar.contains(UInt8(ascii: "=")))
        #expect(!qchar.contains(UInt8(ascii: "?")))
    }

    @Test
    func `the addr-spec set keeps the at sign and the dot unencoded`() {
        let addrSpec = IETF.RFC.`6068`.ByteSet.addrSpec

        #expect(addrSpec.contains(UInt8(ascii: "@")))
        #expect(addrSpec.contains(UInt8(ascii: ".")))
        #expect(!addrSpec.contains(UInt8(ascii: ",")))
        #expect(!addrSpec.contains(UInt8(ascii: "?")))
    }
}

extension `IETF.RFC.6068.Mailto Tests` {

    @Test
    func `spaces and tabs around a mailbox in a list are not part of it`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(headers: [try .cc("\t a@example.com \t,\tb@example.com\t")])

        #expect(mailto.cc.map(\.address) == ["a@example.com", "b@example.com"])
    }

    @Test
    func `the first header of a name gives its text, and every one of them its mailboxes`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(
            headers: [
                try .body("One"), try .subject("First"), try .subject("Second"), try .body("Two"),
                try IETF.RFC.`6068`.Mailto.Header(name: "CC", value: "a@example.com"), try .cc("b@example.com"),
            ]
        )

        #expect(mailto.subject == "First")
        #expect(mailto.body == "One")
        #expect(mailto.cc.map(\.address) == ["a@example.com", "b@example.com"])
        #expect(mailto.bcc.isEmpty)
    }

    @Test
    func `mailtos are equal when their recipients and their headers are`() throws {
        let a = [try IETF.RFC.`5322`.Mailbox("a@example.com")]
        let b = [try IETF.RFC.`5322`.Mailbox("b@example.com")]
        let subject = [try IETF.RFC.`6068`.Mailto.Header.subject("Hi")]
        let mailtos = [
            IETF.RFC.`6068`.Mailto(to: a, headers: subject), IETF.RFC.`6068`.Mailto(to: b, headers: subject),
            IETF.RFC.`6068`.Mailto(to: a),
        ]

        #expect(mailtos[0] == IETF.RFC.`6068`.Mailto(to: a, headers: subject))
        #expect(mailtos[0] != mailtos[1])
        #expect(mailtos[0] != mailtos[2])
        #expect(Set(mailtos).count == 3)
    }

    @Test
    func `an error of a mailto says what is wrong with it`() {
        typealias Error = IETF.RFC.`6068`.Mailto.Error

        #expect(Error.empty.description == "mailto URI cannot be empty")
        #expect(Error.missingScheme("a").description == "mailto URI must start with 'mailto:': 'a'")
        #expect(Error.invalidEmailAddress("a").description == "Invalid email address in mailto URI: 'a'")
        #expect(Error.invalidHeader("a").description == "Invalid header in mailto URI: 'a'")
        #expect(Error.invalidPercentEncoding("%").description == "Invalid percent encoding in mailto URI: '%'")
        #expect(Error.trailingInput(" a").description == "Unexpected input after the mailto URI: ' a'")
    }
}
