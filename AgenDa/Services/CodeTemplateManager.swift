//
//  CodeTemplateManager.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

class CodeTemplateManager {
    
    func getSwiftHelp(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("swiftui") || prompt.contains("SwiftUI") {
            return getSwiftUIHelp(for: prompt, inChinese: inChinese)
        }
        
        if lowercased.contains("function") || lowercased.contains("func") || prompt.contains("函数") {
            if inChinese {
                return """
                🔧 **Swift 函数**
                
                这是一个基本的Swift函数模板：
                
                ```swift
                func functionName(parameter: Type) -> ReturnType {
                    // 您的代码在这里
                    return value
                }
                
                // 示例：
                func greetUser(name: String) -> String {
                    return "您好, \\(name)!"
                }
                
                let greeting = greetUser(name: "开发者")
                print(greeting) // "您好, 开发者!"
                ```
                
                **小贴士：**
                • 使用描述性的函数名
                • 考虑使用默认参数
                • 需要时不要忘记返回类型
                
                您想创建什么特定的函数？
                """
            } else {
                return """
                🔧 **Swift Functions**
                
                Here's a basic Swift function template:
                
                ```swift
                func functionName(parameter: Type) -> ReturnType {
                    // Your code here
                    return value
                }
                
                // Example:
                func greetUser(name: String) -> String {
                    return "Hello, \\(name)!"
                }
                
                let greeting = greetUser(name: "Developer")
                print(greeting) // "Hello, Developer!"
                ```
                
                **Tips:**
                • Use descriptive function names
                • Consider using default parameters
                • Don't forget return types when needed
                
                What specific function are you trying to create?
                """
            }
        }
        
        if lowercased.contains("array") || lowercased.contains("list") {
            return """
            📋 **Swift Arrays**
            
            ```swift
            // Creating arrays
            var numbers: [Int] = [1, 2, 3, 4, 5]
            var names = ["Alice", "Bob", "Charlie"]
            var emptyArray: [String] = []
            
            // Common operations
            numbers.append(6)           // Add element
            numbers.remove(at: 0)       // Remove by index
            numbers.first               // Get first element
            numbers.count               // Get count
            
            // Iteration
            for number in numbers {
                print(number)
            }
            
            // Filtering and mapping
            let evenNumbers = numbers.filter { $0 % 2 == 0 }
            let doubled = numbers.map { $0 * 2 }
            ```
            
            Need help with a specific array operation?
            """
        }
        
        if lowercased.contains("class") || lowercased.contains("struct") {
            return """
            🏗️ **Swift Classes & Structs**
            
            **Struct (Value Type - Recommended for most cases):**
            ```swift
            struct Person {
                let name: String
                var age: Int
                
                func greet() -> String {
                    return "Hi, I'm \\(name) and I'm \\(age) years old"
                }
                
                mutating func haveBirthday() {
                    age += 1
                }
            }
            
            var person = Person(name: "John", age: 25)
            print(person.greet())
            person.haveBirthday()
            ```
            
            **Class (Reference Type):**
            ```swift
            class BankAccount {
                private var balance: Double
                
                init(initialBalance: Double) {
                    self.balance = initialBalance
                }
                
                func deposit(_ amount: Double) {
                    balance += amount
                }
                
                func getBalance() -> Double {
                    return balance
                }
            }
            ```
            
            **When to use what:**
            • Struct: Simple data, value semantics
            • Class: Complex behavior, reference semantics, inheritance
            
            What are you trying to model?
            """
        }
        
        if inChinese {
            return """
            🔥 **Swift 开发帮助**
            
            我可以帮助您学习Swift编程！这里有一些常见话题：
            
            **📱 iOS开发：**
            • SwiftUI视图和布局
            • UIKit基础
            • 数据持久化
            
            **🔧 语言特性：**
            • 函数和闭包
            • 类和结构体
            • 可选类型和错误处理
            
            **📊 数据结构：**
            • 数组和字典
            • 集合和其他集合类型
            • 自定义类型
            
            试试询问具体的Swift概念，比如"SwiftUI按钮"或"Swift数组"！
            
            您想探索哪个Swift主题？
            """
        } else {
            return """
            🔥 **Swift Development Help**
            
            I can help you with Swift programming! Here are some common topics:
            
            **📱 iOS Development:**
            • SwiftUI views and layouts
            • UIKit basics
            • Data persistence
            
            **🔧 Language Features:**
            • Functions and closures
            • Classes and structs
            • Optionals and error handling
            
            **📊 Data Structures:**
            • Arrays and dictionaries
            • Sets and collections
            • Custom types
            
            Try asking about specific Swift concepts like "SwiftUI button" or "Swift arrays"!
            
            What Swift topic would you like to explore?
            """
        }
    }
    
    private func getSwiftUIHelp(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("button") {
            return """
            🔘 **SwiftUI Button**
            
            ```swift
            struct ContentView: View {
                @State private var counter = 0
                
                var body: some View {
                    VStack {
                        Text("Counter: \\(counter)")
                        
                        Button("Tap Me!") {
                            counter += 1
                        }
                        .buttonStyle(.borderedProminent)
                        
                        // Custom styled button
                        Button(action: {
                            counter = 0
                        }) {
                            Text("Reset")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(8)
                        }
                    }
                }
            }
            ```
            
            **Button Styles:**
            • `.bordered` - Simple border
            • `.borderedProminent` - Filled background
            • `.plain` - No styling
            • Custom styling with modifiers
            """
        }
        
        if lowercased.contains("list") || lowercased.contains("foreach") {
            return """
            📋 **SwiftUI Lists**
            
            ```swift
            struct ContentView: View {
                let items = ["Apple", "Banana", "Cherry", "Date"]
                
                var body: some View {
                    NavigationView {
                        List(items, id: \\.self) { item in
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(item)
                            }
                        }
                        .navigationTitle("Fruits")
                    }
                }
            }
            
            // With custom data model
            struct Item: Identifiable {
                let id = UUID()
                let name: String
                let isCompleted: Bool
            }
            
            struct TodoList: View {
                @State private var items = [
                    Item(name: "Buy groceries", isCompleted: false),
                    Item(name: "Walk the dog", isCompleted: true)
                ]
                
                var body: some View {
                    List(items) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            if item.isCompleted {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }
            }
            ```
            """
        }
        
        return """
        🎨 **SwiftUI Help**
        
        SwiftUI is Apple's modern UI framework! Here are key concepts:
        
        **📱 Basic Views:**
        • Text, Button, Image
        • VStack, HStack, ZStack
        • List, ScrollView, LazyVGrid
        
        **🎯 State Management:**
        • @State for local state
        • @Binding for shared state
        • @ObservedObject for external data
        
        **🎨 Styling:**
        • Modifiers (.padding, .background, etc.)
        • Custom styles and themes
        • Animations and transitions
        
        Try asking about "SwiftUI button", "SwiftUI list", or "SwiftUI navigation"!
        """
    }
    
    func getPythonHelp(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("function") || lowercased.contains("def") {
            return """
            🐍 **Python Functions**
            
            ```python
            # Basic function
            def greet(name):
                return f"Hello, {name}!"
            
            # Function with default parameters
            def calculate_area(length, width=1):
                return length * width
            
            # Function with multiple return values
            def get_name_age():
                return "Alice", 25
            
            # Usage
            message = greet("Python Developer")
            area = calculate_area(5, 3)
            square_area = calculate_area(4)  # width defaults to 1
            name, age = get_name_age()
            
            print(message)  # Hello, Python Developer!
            ```
            
            **Python Function Tips:**
            • Use descriptive names with underscores
            • Add type hints for clarity
            • Document with docstrings
            """
        }
        
        if lowercased.contains("list") || lowercased.contains("array") {
            return """
            📋 **Python Lists**
            
            ```python
            # Creating lists
            numbers = [1, 2, 3, 4, 5]
            names = ["Alice", "Bob", "Charlie"]
            empty_list = []
            
            # Common operations
            numbers.append(6)           # Add element
            numbers.remove(3)           # Remove by value
            numbers.pop(0)              # Remove by index
            len(numbers)                # Get length
            
            # List comprehensions (powerful!)
            squares = [x**2 for x in range(10)]
            even_numbers = [x for x in numbers if x % 2 == 0]
            
            # Iteration
            for number in numbers:
                print(number)
            
            for i, name in enumerate(names):
                print(f"{i}: {name}")
            ```
            
            **Pro Tips:**
            • Use list comprehensions for transformations
            • Remember lists are mutable
            • Consider using sets for unique items
            """
        }
        
        return """
        🐍 **Python Programming Help**
        
        Python is great for beginners and powerful for experts! Key areas:
        
        **🔧 Basics:**
        • Functions and classes
        • Lists, dictionaries, sets
        • Control flow (if/for/while)
        
        **📊 Data Science:**
        • NumPy for numerical computing
        • Pandas for data analysis
        • Matplotlib for visualization
        
        **🌐 Web Development:**
        • Flask/Django for web apps
        • FastAPI for APIs
        • Requests for HTTP calls
        
        What Python concept would you like to explore?
        """
    }
    
    func getJavaScriptHelp(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("function") {
            return """
            ⚡ **JavaScript Functions**
            
            ```javascript
            // Function declaration
            function greet(name) {
                return `Hello, ${name}!`;
            }
            
            // Arrow function (modern)
            const add = (a, b) => a + b;
            
            // Function with default parameters
            const calculateArea = (length, width = 1) => {
                return length * width;
            };
            
            // Async function
            async function fetchData(url) {
                try {
                    const response = await fetch(url);
                    const data = await response.json();
                    return data;
                } catch (error) {
                    console.error('Error:', error);
                }
            }
            
            // Usage
            console.log(greet("JavaScript"));
            console.log(add(5, 3));
            console.log(calculateArea(4)); // width defaults to 1
            ```
            
            **Modern JavaScript Tips:**
            • Prefer arrow functions for short functions
            • Use async/await for promises
            • Destructure parameters when possible
            """
        }
        
        if lowercased.contains("array") {
            return """
            📋 **JavaScript Arrays**
            
            ```javascript
            // Creating arrays
            const numbers = [1, 2, 3, 4, 5];
            const names = ["Alice", "Bob", "Charlie"];
            const mixed = [1, "hello", true, null];
            
            // Modern array methods
            const doubled = numbers.map(n => n * 2);
            const evens = numbers.filter(n => n % 2 === 0);
            const sum = numbers.reduce((acc, n) => acc + n, 0);
            
            // Adding/removing elements
            numbers.push(6);           // Add to end
            numbers.unshift(0);        // Add to beginning
            numbers.pop();             // Remove from end
            numbers.shift();           // Remove from beginning
            
            // Iteration
            numbers.forEach(num => console.log(num));
            
            for (const [index, name] of names.entries()) {
                console.log(`${index}: ${name}`);
            }
            ```
            
            **Pro Tips:**
            • Use map/filter/reduce instead of loops
            • Spread operator [...] for copying arrays
            • Array.from() for array-like objects
            """
        }
        
        return """
        ⚡ **JavaScript Development Help**
        
        JavaScript powers the web and beyond! Key areas:
        
        **🌐 Web Development:**
        • DOM manipulation
        • Event handling
        • Fetch API for HTTP requests
        
        **🚀 Modern JS:**
        • ES6+ features (arrow functions, destructuring)
        • Promises and async/await
        • Modules and imports
        
        **📱 Frameworks:**
        • React for UIs
        • Node.js for servers
        • Express for web APIs
        
        What JavaScript topic interests you?
        """
    }
    
    func getGeneralCodingHelp(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("debug") || lowercased.contains("error") {
            return """
            🐛 **Debugging Tips**
            
            **Step-by-Step Debugging:**
            1. **Read the error message** - It usually tells you what's wrong
            2. **Check the line number** - Start there, but error might be earlier
            3. **Print/log values** - See what variables contain
            4. **Break it down** - Comment out code to isolate the problem
            5. **Check syntax** - Missing brackets, semicolons, etc.
            
            **Common Issues:**
            • **Typos** in variable/function names
            • **Type mismatches** (string vs number)
            • **Null/undefined values**
            • **Scope issues** (variable not accessible)
            • **Logic errors** (wrong conditions)
            
            **Debugging Tools:**
            • Console.log() / print() statements
            • Debugger breakpoints
            • Step-through debugging
            • Code linting tools
            
            What specific error are you encountering?
            """
        }
        
        if lowercased.contains("best practice") || lowercased.contains("clean code") {
            return """
            ✨ **Clean Code Best Practices**
            
            **📝 Naming:**
            • Use descriptive names (getUserData vs getData)
            • Be consistent with naming conventions
            • Avoid abbreviations and single letters (except i, j for loops)
            
            **🔧 Functions:**
            • Keep functions small (< 20 lines ideally)
            • One responsibility per function
            • Use pure functions when possible (no side effects)
            
            **📁 Organization:**
            • Group related code together
            • Use consistent indentation
            • Add comments for WHY, not WHAT
            
            **🛡️ Error Handling:**
            • Handle edge cases
            • Validate inputs
            • Use try-catch blocks appropriately
            
            **🧪 Testing:**
            • Write tests for critical functions
            • Test edge cases and error conditions
            • Keep tests simple and focused
            
            Which aspect of clean code interests you most?
            """
        }
        
        return """
        💻 **General Programming Help**
        
        I can help with programming concepts across languages:
        
        **🏗️ Fundamentals:**
        • Functions and variables
        • Control flow (if/else, loops)
        • Data structures (arrays, objects)
        
        **🎯 Problem Solving:**
        • Breaking down problems
        • Algorithm thinking
        • Debugging strategies
        
        **✨ Best Practices:**
        • Clean code principles
        • Error handling
        • Testing approaches
        
        **🚀 Next Steps:**
        • Code organization
        • Performance optimization
        • Design patterns
        
        What programming challenge are you working on?
        """
    }
}