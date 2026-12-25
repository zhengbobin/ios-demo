//
//  BackoffCalculator.swift
//  对应第 33 篇：弱网重连的指数退避 + 抖动
//

import Foundation

/// 把退避算法抽成纯函数，方便单元测试，不依赖真实网络
enum BackoffCalculator {
    /// 返回第 retry 次重连的等待秒数（retry 从 0 开始）
    /// 公式：base * 2^min(retry, cap) * random(in: 1...2)
    static func delay(retry: Int, base: Double = 1.0, cap: Int = 5,
                      jitter: Double = 1.0) -> Double {
        let exponent = Double(min(max(retry, 0), cap))
        return base * pow(2, exponent) * jitter
    }

    /// 供界面展示的前 6 次退避区间（抖动范围 1~2 倍）
    static func previewSequence(base: Double = 1.0, cap: Int = 5) -> [String] {
        (0..<6).map { i in
            let low = delay(retry: i, base: base, cap: cap, jitter: 1.0)
            let high = delay(retry: i, base: base, cap: cap, jitter: 2.0)
            return String(format: "第 %d 次重试：%.0f ~ %.0f 秒", i + 1, low, high)
        }
    }
}
