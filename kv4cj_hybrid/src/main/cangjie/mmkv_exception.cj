package kv4cj

class MMKVException <: Exception {
    let code: Int32

    init(code: Int32, message: String) {
        super(message)
        this.code = code
    }

    public override func toString(): String {
        "MMKVException(code=${code}, message=\"${this.message}\")"
    }
}
