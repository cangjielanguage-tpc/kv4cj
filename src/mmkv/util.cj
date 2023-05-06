/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package mmkv

/*
 * The class is MMKV exception handling
 */
public class MMKVException <: Exception {
    public init() {
        super()
    }

    public init(messages: String) {
        super(messages)
    }
}
