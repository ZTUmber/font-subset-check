# font-subset-check

交付字幕或排版文件前，可以用这个工具检查字体能否显示稿件指定的字符。比如“礼”能正常显示，同一个字后面加上异体字选择符，却可能在裁剪后的字体里丢掉指定字形。工具逐处报告缺字或缺失的字形变体，并标出原稿的行列。

## 运行示例

安装 [MoonBit 工具链](https://www.moonbitlang.com/download/)，在项目根目录运行以下命令。

```sh
moon update
moon test
moon run cmd/check -- examples/full.ttf examples/copy.txt
moon run cmd/check -- examples/subset.ttf examples/copy.txt
```

第一份字体能覆盖整份样稿，命令没有输出。第二份保留了“礼”，缺少“按”和样稿指定的“礼”的变体，输出如下。

```text
examples/copy.txt:2:1 U+6309 missing glyph
examples/copy.txt:2:2 U+793C U+FE00 missing variation sequence
```

可以在字体路径后列出多份 UTF-8 纯文本。行列从 1 开始，列按 Unicode 码点计数。文件开头的 UTF-8 字节序标记会跳过。制表符占一列，CRLF、LF 和 CR 均表示换行。文件开头、换行、制表符或另一个选择符之后单独出现的选择符会单独报出。缺字明细写到标准输出，文件或格式错误写到标准错误。

| 退出码 | 含义 |
| --- | --- |
| 0 | 全部稿件检查完毕，在下述范围内未发现缺字、缺失的变体映射或孤立选择符 |
| 1 | 至少一处缺少映射，或选择符缺少基础字符 |
| 2 | 参数不足，或有字体、稿件无法读取或解析 |

## 检查范围

工具通过 [moon_skrifa](https://mooncakes.io/docs/Milky2018/moon_skrifa) 读取 TTF、OTF 和 TTC 的字符映射。对于 TTC 字体集合，工具检查其中的第一套字体。常规字符查 OpenType cmap 格式 4 或 12。对于 VS1 至 VS256（U+FE00 至 U+FE0F、U+E0100 至 U+E01EF），缺少格式 14 的对应映射就会报告。蒙古文自由变体选择符也可能在排版时生效，缺少显式映射时工具只核对基础字符。请在实际排版软件中查看蒙古文字形、连字、复杂文字整形、字体回退及最终画面。[OpenType 字符映射规范](https://learn.microsoft.com/en-us/typography/opentype/spec/cmap)

两份示例字体专为本项目生成，字形使用简单几何图形，便于复现字符映射的差异。代码及样例采用 [MIT 许可证](LICENSE)。
