package gen

import (
	"fmt"
	"go/parser"
	"go/token"
	"os"
	"strings"
	"text/template"
)

// TypeScript 类型定义模板
const tsTemplate = `
declare function {{.Name}}({{.Params}}): {{.ReturnType}};
`

type Function struct {
	Name       string
	Params     string
	ReturnType string
}

func main() {
	// 打开 Go 源代码文件
	file, err := os.Open("main.go")
	if err != nil {
		fmt.Println("Error opening file:", err)
		return
	}
	defer file.Close()

	// 创建一个文件扫描器
	fs := token.NewFileSet()

	// 解析 Go 源代码文件，获取 AST
	node, err := parser.ParseFile(fs, "main.go", file, parser.ParseComments)
	if err != nil {
		fmt.Println("Error parsing file:", err)
		return
	}

	// 创建一个文件来写入 TypeScript 定义
	outFile, err := os.Create("generated.d.ts")
	if err != nil {
		fmt.Println("Error creating .d.ts file:", err)
		return
	}
	defer outFile.Close()

	// 创建一个模板
	tmpl, err := template.New("ts").Parse(tsTemplate)
	if err != nil {
		fmt.Println("Error parsing template:", err)
		return
	}

	// 遍历 Go 文件中的所有注释和函数
	for _, commentGroup := range node.Comments {
		for _, comment := range commentGroup.List {
			if strings.HasPrefix(comment.Text, "// export") {
				// 找到标记为 // export 的函数
				// 提取该函数的名字、参数和返回值
				// 这里只做一个简单的示例，假设所有函数都是单一参数类型和返回类型
				fnName := commentGroup.List[0].Text // 假设注释和函数紧挨在一起
				fnName = strings.TrimSpace(fnName)

				// 生成函数的 TypeScript 类型签名
				fn := Function{
					Name:       fnName,
					Params:     "a: number, b: number", // 简单示例，假设两个参数
					ReturnType: "number",               // 假设返回值是 number
				}

				// 使用模板生成 TypeScript 代码
				err = tmpl.Execute(outFile, fn)
				if err != nil {
					fmt.Println("Error executing template:", err)
					return
				}
			}
		}
	}

	fmt.Println("TypeScript definitions generated successfully!")
}
