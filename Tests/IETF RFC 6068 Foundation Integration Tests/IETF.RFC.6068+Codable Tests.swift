import Foundation
import IETF_RFC_5322
import IETF_RFC_6068
import IETF_RFC_6068_Foundation_Integration
import Testing

@Suite
struct `IETF.RFC.6068+Codable Tests` {

    @Test
    func `a header codes as its name and value`() throws {
        let header = try IETF.RFC.`6068`.Mailto.Header.subject("Hello World")

        let encoded = try JSONEncoder().encode(header)

        #expect(try JSONDecoder().decode(IETF.RFC.`6068`.Mailto.Header.self, from: encoded) == header)
    }

    @Test
    func `a mailto codes as its recipients and headers`() throws {
        let mailto = IETF.RFC.`6068`.Mailto(
            to: [try IETF.RFC.`5322`.Mailbox("jane@example.com")],
            headers: [try .subject("Hello"), try .body("See you soon")]
        )

        let encoded = try JSONEncoder().encode(mailto)

        #expect(try JSONDecoder().decode(IETF.RFC.`6068`.Mailto.self, from: encoded) == mailto)
    }

    @Test
    func `a mailto without recipients or headers decodes from an empty object`() throws {
        let decoded = try JSONDecoder().decode(IETF.RFC.`6068`.Mailto.self, from: Data("{}".utf8))

        #expect(decoded == IETF.RFC.`6068`.Mailto())
    }
}
