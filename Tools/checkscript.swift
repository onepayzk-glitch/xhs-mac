//
//  checkscript.swift
//
//  在打包前把注入用的运行时 JS 解析一遍。
//  这段脚本是拼在 Swift 字符串里的，缺一个括号编译器也不会报，
//  装到 app 里就是"主题、侧栏、设置整片失效"，所以必须在构建时拦下来。
//

import Foundation
import JavaScriptCore

@main
struct CheckScript {
    static func main() {
        let source = ReaderStyle.runtimeScript
        guard let ctx = JSContext() else {
            FileHandle.standardError.write("❌ 无法创建 JSContext\n".data(using: .utf8)!)
            exit(1)
        }
        // 包进函数体，只解析不执行
        _ = ctx.evaluateScript("(function(){\n" + source + "\n})")
        if let error = ctx.exception,
           let name = error.objectForKeyedSubscript("name")?.toString(),
           name == "SyntaxError" {
            let message = error.objectForKeyedSubscript("message")?.toString() ?? "(no message)"
            FileHandle.standardError.write(
                "❌ 运行时脚本语法错误：\(message)\n".data(using: .utf8)!)
            exit(1)
        }
        print("✅ 运行时脚本语法检查通过（\(source.count) 字符）")
    }
}
