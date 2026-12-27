import IETF_RFC_6068
import Testing

@Suite
struct `IETF.RFC.6068.Mailto.Header Tests` {

    @Test
    func `the factories name the common headers`() throws {
        #expect(try IETF.RFC.`6068`.Mailto.Header.subject("Test").name == "subject")
        #expect(try IETF.RFC.`6068`.Mailto.Header.body("Content").name == "body")
        #expect(try IETF.RFC.`6068`.Mailto.Header.cc("a@example.com").name == "cc")
        #expect(try IETF.RFC.`6068`.Mailto.Header.bcc("b@example.com").name == "bcc")
        #expect(try IETF.RFC.`6068`.Mailto.Header.to("c@example.com").name == "to")
        #expect(try IETF.RFC.`6068`.Mailto.Header.inReplyTo("<id@example.com>").name == "in-reply-to")
    }

    @Test
    func `a header may carry an empty value`() throws {
        let header = try IETF.RFC.`6068`.Mailto.Header.body("")

        #expect(header.value.isEmpty)
    }

    @Test
    func `an empty header name is rejected`() {
        #expect(throws: IETF.RFC.`6068`.Mailto.Header.Error.emptyName("Hello")) {
            try IETF.RFC.`6068`.Mailto.Header(name: "", value: "Hello")
        }
    }

    @Test
    func `headers compare their names case-insensitively`() throws {
        let lower = try IETF.RFC.`6068`.Mailto.Header(name: "subject", value: "Hello")
        let upper = try IETF.RFC.`6068`.Mailto.Header(name: "Subject", value: "Hello")

        #expect(lower == upper)
    }

    @Test
    func `headers compare their values exactly`() throws {
        let hello = try IETF.RFC.`6068`.Mailto.Header.subject("Hello")
        let shouted = try IETF.RFC.`6068`.Mailto.Header.subject("HELLO")

        #expect(hello != shouted)
    }
}

extension `IETF.RFC.6068.Mailto.Header Tests` {

    @Test
    func `headers and mailtos that differ only in the case of a name are one member of a set`() throws {
        let lower = try IETF.RFC.`6068`.Mailto.Header(name: "subject", value: "Hello")
        let upper = try IETF.RFC.`6068`.Mailto.Header(name: "Subject", value: "Hello")
        let headers: Set = [lower, upper]
        let mailtos: Set = [
            IETF.RFC.`6068`.Mailto(headers: [lower]),
            IETF.RFC.`6068`.Mailto(headers: [upper]),
        ]

        #expect(headers.count == 1)
        #expect(mailtos.count == 1)
    }
}

extension `IETF.RFC.6068.Mailto.Header Tests` {

    @Test
    func `only the letters A to Z of a name have a second case`() throws {
        func header(_ name: String) throws(IETF.RFC.`6068`.Mailto.Header.Error) -> IETF.RFC.`6068`.Mailto.Header {
            try IETF.RFC.`6068`.Mailto.Header(name: name, value: "x")
        }

        #expect(try header("AZ") == header("az"))
        #expect(try header("@") != header("`"))
        #expect(try header("[") != header("{"))
        #expect(try header("cc") != header("bcc"))
        #expect(try Set([header("AZ"), header("az"), header("@"), header("`"), header("["), header("{")]).count == 5)
    }

    @Test
    func `an error of a header says what is wrong with it`() {
        typealias Error = IETF.RFC.`6068`.Mailto.Header.Error

        #expect(Error.empty.description == "Header field cannot be empty")
        #expect(Error.missingEquals("a").description == "Header field must contain '=': 'a'")
        #expect(Error.emptyName("=a").description == "Header field name cannot be empty: '=a'")
        #expect(Error.invalidPercentEncoding("%").description == "Invalid percent encoding in header: '%'")
        #expect(Error.trailingInput("&a").description == "Unexpected input after the header field: '&a'")
    }
}
