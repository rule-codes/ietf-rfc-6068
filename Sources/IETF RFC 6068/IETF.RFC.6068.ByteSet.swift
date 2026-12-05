public import IETF_RFC_3986

extension IETF.RFC.`6068` {

    public enum ByteSet {}
}

extension IETF.RFC.`6068`.ByteSet {

    public static let someDelims = IETF.RFC.`3986`.ByteSet(
        ascii: "!$'()*+,;:@"
    )

    public static let qchar = IETF.RFC.`3986`.ByteSet.unreserved.union(someDelims)

    public static let addrSpec = IETF.RFC.`3986`.ByteSet.unreserved.union(
        IETF.RFC.`3986`.ByteSet(ascii: "@.")
    )
}
