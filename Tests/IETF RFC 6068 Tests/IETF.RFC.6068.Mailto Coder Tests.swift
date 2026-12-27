#if Coder
    import ASCII
    import Binary
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_5322
    import IETF_RFC_6068
    import Testing

    extension `IETF.RFC.6068.Mailto Tests` {
        @Suite
        struct Coder {

            @Test
            func `parses a single recipient`() throws {
                var input = [Byte](utf8: "mailto:chris@example.com")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.map(\.address) == ["chris@example.com"])
                #expect(mailto.headers.isEmpty)
                #expect(input.isEmpty)
            }

            @Test
            func `parses a subject header`() throws {
                var input = [Byte](utf8: "mailto:infobot@example.com?subject=current-issue")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.map(\.address) == ["infobot@example.com"])
                #expect(mailto.subject == "current-issue")
            }

            @Test
            func `decodes a percent-encoded body`() throws {
                var input = [Byte](utf8: "mailto:infobot@example.com?body=send%20current-issue")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.body == "send current-issue")
            }

            @Test
            func `parses several headers separated by ampersands`() throws {
                var input = [Byte](utf8: "mailto:user@example.com?subject=Test&body=Hello")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.subject == "Test")
                #expect(mailto.body == "Hello")
            }

            @Test
            func `parses comma-separated recipients`() throws {
                var input = [Byte](utf8: "mailto:user1@example.com,user2@example.com")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.map(\.address) == ["user1@example.com", "user2@example.com"])
            }

            @Test
            func `parses headers without any path recipient`() throws {
                var input = [Byte](utf8: "mailto:?to=user@example.com&subject=Test")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.isEmpty)
                #expect(mailto.allTo.map(\.address) == ["user@example.com"])
                #expect(mailto.subject == "Test")
            }

            @Test
            func `a percent-encoded comma inside a quoted local part stays one recipient`() throws {
                var input = [Byte](utf8: "mailto:%22ab%2Ccd%22@example.com")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.map(\.address) == ["\"ab,cd\"@example.com"])
            }

            @Test
            func `a literal comma still separates recipients beside an encoded one`() throws {
                var input = [Byte](utf8: "mailto:a@example.com,%22x%2Cy%22@example.org")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.map(\.address) == ["a@example.com", "\"x,y\"@example.org"])
            }

            @Test
            func `the scheme reads case-insensitively`() throws {
                var input = [Byte](utf8: "MAILTO:chris@example.com")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.to.map(\.address) == ["chris@example.com"])
            }

            @Test
            func `stops at whitespace and at a fragment`() throws {
                var input = [Byte](utf8: "mailto:chris@example.com?subject=Hi#top rest")[...]
                let mailto = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(mailto.subject == "Hi")
                #expect(input == [Byte](utf8: "#top rest")[...])
            }

            @Test
            func `rejects empty input`() {
                var input = [Byte](utf8: "")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Error.empty) {
                    try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                }
            }

            @Test
            func `rejects a missing scheme and restores the cursor`() {
                var input = [Byte](utf8: "user@example.com")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Error.missingScheme("user@example.com")) {
                    try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "user@example.com")[...])
            }

            @Test
            func `rejects a recipient that is not a mailbox and restores the cursor`() {
                var input = [Byte](utf8: "mailto:not-a-mailbox")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Error.invalidEmailAddress("not-a-mailbox")) {
                    try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "mailto:not-a-mailbox")[...])
            }

            @Test
            func `rejects a header without an equals sign`() {
                var input = [Byte](utf8: "mailto:chris@example.com?subject")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Error.self) {
                    try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "mailto:chris@example.com?subject")[...])
            }

            @Test
            func `serializes recipients and headers with percent-encoding`() throws {
                let mailto = IETF.RFC.`6068`.Mailto(
                    to: [try IETF.RFC.`5322`.Mailbox("user@example.com")],
                    headers: [try .subject("Hello World"), try .body("Message content")]
                )
                var bytes132: [Byte] = []
                try IETF.RFC.`6068`.Mailto.coder.serialize(mailto, into: &bytes132)
                #expect(bytes132 == [Byte](utf8: "mailto:user@example.com?subject=Hello%20World&body=Message%20content"))
            }

            @Test
            func `serializes only the addr-spec of a recipient with a display name`() throws {
                let mailto = IETF.RFC.`6068`.Mailto(to: [try IETF.RFC.`5322`.Mailbox("Jane Doe <jane@example.com>")])
                var bytes138: [Byte] = []
                try IETF.RFC.`6068`.Mailto.coder.serialize(mailto, into: &bytes138)
                #expect(bytes138 == [Byte](utf8: "mailto:jane@example.com"))
            }

            @Test
            func `serializes several recipients separated by commas`() throws {
                let mailto = IETF.RFC.`6068`.Mailto(
                    to: [try IETF.RFC.`5322`.Mailbox("a@example.com"), try IETF.RFC.`5322`.Mailbox("b@example.com")]
                )
                var bytes146: [Byte] = []
                try IETF.RFC.`6068`.Mailto.coder.serialize(mailto, into: &bytes146)
                #expect(bytes146 == [Byte](utf8: "mailto:a@example.com,b@example.com"))
            }

            @Test
            func `round-trips through its text form`() throws {
                let mailto = IETF.RFC.`6068`.Mailto(
                    to: [try IETF.RFC.`5322`.Mailbox("Jane Doe <jane@example.com>")],
                    headers: [try .subject("Hello World & more"), try .cc("manager@example.com")]
                )
                var bytes155: [Byte] = []
                try IETF.RFC.`6068`.Mailto.coder.serialize(mailto, into: &bytes155)
                var input = bytes155[...]
                let reparsed = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                #expect(reparsed.to.map(\.address) == ["jane@example.com"])
                #expect(reparsed.subject == "Hello World & more")
                #expect(reparsed.cc.map(\.address) == ["manager@example.com"])
                #expect(input.isEmpty)
            }
        }
    }

    extension `IETF.RFC.6068.Mailto Tests`.Coder {

        static func refusal(_ text: String) -> (IETF.RFC.`6068`.Mailto.Error?, rest: String) {
            var input = [Byte](utf8: text)[...]
            do throws(IETF.RFC.`6068`.Mailto.Error) {
                _ = try IETF.RFC.`6068`.Mailto.coder.parse(&input)
                return (nil, String(decoding: input.map(\.bitPattern), as: UTF8.self))
            } catch {
                return (error, String(decoding: input.map(\.bitPattern), as: UTF8.self))
            }
        }

        @Test
        func `a refusal says what is wrong and leaves the whole input unread`() {
            for (text, error) in [
                ("mailt", IETF.RFC.`6068`.Mailto.Error.missingScheme("mailt")),
                ("mail to:a@example.com", .missingScheme("mail")),
                (" mailto:a@example.com", .empty),
                ("mailto:a@example.com,nobody", .invalidEmailAddress("nobody")),
                ("mailto:?a=b&=c", .invalidHeader("Header field name cannot be empty: '=c'")),
                ("mailto:?subject", .invalidHeader("Header field must contain '=': 'subject'")),
            ] {
                let refusal = Self.refusal(text)
                #expect(refusal.0 == error)
                #expect(refusal.rest == text)
            }
        }

        @Test
        func `the scheme reads the letters A to Z in either case and no other byte in their place`() {
            #expect(Self.refusal("MaIlTo:a@example.com").0 == nil)
            #expect(Self.refusal("mailto\u{1A}a@example.com").0 == .missingScheme("mailto"))
            #expect(Self.refusal("mailtoZa@example.com").0 == .missingScheme("mailtoZa@example.com"))
        }

        @Test
        func `empty header fields are skipped`() throws {
            let mailto = try IETF.RFC.`6068`.Mailto(ascii: [Byte](utf8: "mailto:?&&subject=Hi&&body=Yo&"))
            #expect(mailto.headers == [try .subject("Hi"), try .body("Yo")])
            #expect(try IETF.RFC.`6068`.Mailto(ascii: [Byte](utf8: "mailto:?")) == IETF.RFC.`6068`.Mailto())
        }

        @Test(arguments: [" ", "\t", "\0", "\u{7F}", "#"])
        func `a space, a control byte and a fragment end the URI, in the path and in a header`(end: String) {
            for text in ["mailto:a@example.com", "mailto:?", "mailto:?subject=Hi"] {
                let result = Self.refusal(text + end + "rest")
                #expect(result.0 == nil)
                #expect(result.rest == end + "rest")
            }
        }

        @Test
        func `every form of a mailto is written in ASCII, whatever its text`() throws {
            let mailto = IETF.RFC.`6068`.Mailto(
                to: [try IETF.RFC.`5322`.Mailbox("\"a,b\"@example.com"), try IETF.RFC.`5322`.Mailbox("c+d@example.com")],
                headers: [try .subject("é=\u{7F}?"), try .body("~!$'()*+,;:@-._")]
            )
            let text = "mailto:%22a%2Cb%22@example.com,c%2Bd@example.com?subject=%C3%A9%3D%7F%3F&body=~!$'()*+,;:@-._"
            var ascii: [ASCII.Code] = []
            IETF.RFC.`6068`.Mailto.serialize(mailto, into: &ascii)
            var header: [ASCII.Code] = []
            IETF.RFC.`6068`.Mailto.Header.serialize(try .subject("é"), into: &header)

            #expect(ascii.map(\.byte) == [Byte](utf8: text))
            #expect(mailto.description == text)
            #expect(header.map(\.byte) == [Byte](utf8: "subject=%C3%A9"))
            #expect(try IETF.RFC.`6068`.Mailto(ascii: [Byte](utf8: text)) == mailto)
        }
    }
#endif
