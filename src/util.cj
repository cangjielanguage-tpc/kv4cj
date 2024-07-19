/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2024. All rights reserved.
 */

package kv4cj

/*
 * The class is MMKV exception handling
 */
public class MMKVException <: Exception {
    private var messages: String = ""
    public init() {
        super()
    }

    public init(messages: String) {
        super(messages)
        this.messages = messages
    }

    public override func toString(): String {
        return "MMKVException: ${messages}"
    }
}
