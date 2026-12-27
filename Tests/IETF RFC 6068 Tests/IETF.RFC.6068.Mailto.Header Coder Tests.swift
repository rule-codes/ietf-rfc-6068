#if Coder
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_6068
    import Testing

    extension `IETF.RFC.6068.Mailto.Header Tests` {
        @Suite
        struct Coder {

            @Test
            func `parses a name and a percent-decoded value`() throws {
                var input = [Byte](utf8: "subject=Hello%20World")[...]
                let header = try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                #expect(header.name == "subject")
                #expect(header.value == "Hello World")
                #expect(input.isEmpty)
            }

            @Test
            func `stops at the ampersand`() throws {
                var input = [Byte](utf8: "subject=Test&body=Hello")[...]
                let header = try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                #expect(header == (try .subject("Test")))
                #expect(input == [Byte](utf8: "&body=Hello")[...])
            }

            @Test
            func `a value may be empty`() throws {
                var input = [Byte](utf8: "body=")[...]
                let header = try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                #expect(header.name == "body")
                #expect(header.value.isEmpty)
            }

            @Test
            func `a percent-encoded name is decoded`() throws {
                var input = [Byte](utf8: "in%2Dreply%2Dto=%3Cid@example.com%3E")[...]
                let header = try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                #expect(header.name == "in-reply-to")
                #expect(header.value == "<id@example.com>")
            }

            @Test
            func `rejects empty input`() {
                var input = [Byte](utf8: "")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Header.Error.empty) {
                    try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                }
            }

            @Test
            func `rejects a field without an equals sign and restores the cursor`() {
                var input = [Byte](utf8: "subject")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Header.Error.missingEquals("subject")) {
                    try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "subject")[...])
            }

            @Test
            func `rejects an empty name and restores the cursor`() {
                var input = [Byte](utf8: "=value")[...]
                #expect(throws: IETF.RFC.`6068`.Mailto.Header.Error.emptyName("=value")) {
                    try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "=value")[...])
            }

            @Test
            func `serializes with percent-encoding outside qchar`() throws {
                let header = try IETF.RFC.`6068`.Mailto.Header(name: "a name", value: "Hello World & more")
                var bytes75: [Byte] = []
                try IETF.RFC.`6068`.Mailto.Header.coder.serialize(header, into: &bytes75)
                #expect(bytes75 == [Byte](utf8: "a%20name=Hello%20World%20%26%20more"))
            }

            @Test
            func `round-trips through its text form`() throws {
                let header = try IETF.RFC.`6068`.Mailto.Header.subject("Hello World & more")
                var bytes81: [Byte] = []
                try IETF.RFC.`6068`.Mailto.Header.coder.serialize(header, into: &bytes81)
                var input = bytes81[...]
                #expect(try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input) == header)
                #expect(input.isEmpty)
            }
        }
    }

    extension `IETF.RFC.6068.Mailto.Header Tests`.Coder {

        @Test
        func `a whole header is read from its bytes and nothing may follow`() throws {
            let header = try IETF.RFC.`6068`.Mailto.Header(ascii: [Byte](utf8: "subject=Test"))

            #expect(header == (try .subject("Test")))
            #expect(throws: IETF.RFC.`6068`.Mailto.Header.Error.trailingInput("&body=Hello")) {
                _ = try IETF.RFC.`6068`.Mailto.Header(ascii: [Byte](utf8: "subject=Test&body=Hello"))
            }
        }
    }

    extension `IETF.RFC.6068.Mailto.Header Tests`.Coder {

        @Test
        func `only the first equals sign separates the name from the value`() throws {
            #expect(try IETF.RFC.`6068`.Mailto.Header(ascii: [Byte](utf8: "body=a=b")) == .body("a=b"))
            #expect(try IETF.RFC.`6068`.Mailto.Header(ascii: [Byte](utf8: "body==")) == .body("="))
        }

        @Test
        func `a name that is only an equals sign is refused with the whole field`() {
            var input = [Byte](utf8: "=&a=b")[...]
            #expect(throws: IETF.RFC.`6068`.Mailto.Header.Error.emptyName("=")) {
                try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
            }
            #expect(input == [Byte](utf8: "=&a=b")[...])
        }
    }
#endif
