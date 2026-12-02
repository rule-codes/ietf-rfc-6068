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
