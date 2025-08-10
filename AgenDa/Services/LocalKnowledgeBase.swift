//
//  LocalKnowledgeBase.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

class LocalKnowledgeBase {
    
    func getAppDevelopmentAdvice(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("ios") || lowercased.contains("iphone") {
            return """
            📱 **iOS App Development Guide**
            
            **🚀 Getting Started:**
            1. **Learn Swift** - Apple's modern programming language
            2. **Master SwiftUI** - Declarative UI framework (recommended for new apps)
            3. **Understand MVC/MVVM** - Architecture patterns
            4. **Practice with Xcode** - Apple's development environment
            
            **📋 Essential Skills:**
            • **SwiftUI** for modern interfaces
            • **Core Data** for data persistence
            • **Networking** with URLSession
            • **App lifecycle** and state management
            
            **🛠️ Development Process:**
            ```
            1. Plan your app (wireframes, user stories)
            2. Set up Xcode project
            3. Design your data model
            4. Build core features first
            5. Add UI polish
            6. Test on different devices
            7. Submit to App Store
            ```
            
            **📚 Learning Resources:**
            • Apple's Swift documentation
            • SwiftUI tutorials
            • Human Interface Guidelines
            • Xcode documentation
            
            **💡 Pro Tips:**
            • Start simple, add complexity gradually
            • Test on real devices, not just simulator
            • Follow Apple's design guidelines
            • Use version control (Git) from day one
            
            What specific aspect of iOS development interests you?
            """
        }
        
        if lowercased.contains("web") || lowercased.contains("website") {
            return """
            🌐 **Web App Development Guide**
            
            **🎯 Frontend (What users see):**
            • **HTML** - Structure and content
            • **CSS** - Styling and layout
            • **JavaScript** - Interactivity and logic
            
            **🚀 Modern Frontend:**
            • **React** - Component-based UI library
            • **Vue.js** - Progressive framework
            • **TypeScript** - JavaScript with types
            • **Tailwind CSS** - Utility-first styling
            
            **⚙️ Backend (Server-side):**
            • **Node.js** - JavaScript on the server
            • **Python** (Django, Flask, FastAPI)
            • **Databases** (PostgreSQL, MongoDB)
            • **APIs** (REST, GraphQL)
            
            **🛠️ Development Tools:**
            • **VS Code** - Popular code editor
            • **Git** - Version control
            • **npm/yarn** - Package management
            • **Browser DevTools** - Debugging
            
            **📋 Typical Project Structure:**
            ```
            my-web-app/
            ├── frontend/        (React, Vue, etc.)
            ├── backend/         (Node.js, Python, etc.)
            ├── database/        (SQL scripts, migrations)
            └── docs/           (Documentation)
            ```
            
            **💡 Learning Path:**
            1. Master HTML, CSS, JavaScript basics
            2. Learn a frontend framework (React recommended)
            3. Understand backend concepts (APIs, databases)
            4. Build full-stack projects
            5. Deploy to the cloud (Vercel, Netlify, AWS)
            
            What type of web app are you planning to build?
            """
        }
        
        if lowercased.contains("mobile") {
            return """
            📱 **Mobile App Development Options**
            
            **🍎 Native iOS (Swift/SwiftUI):**
            **Pros:** Best performance, full platform access, Apple's latest features
            **Cons:** iOS only, requires Mac for development
            **Best for:** Apps needing top performance, iOS-specific features
            
            **🤖 Native Android (Kotlin/Java):**
            **Pros:** Best Android performance, full platform access
            **Cons:** Android only, separate codebase from iOS
            **Best for:** Android-focused apps, Google services integration
            
            **⚡ Cross-Platform Options:**
            
            **React Native:**
            • Use JavaScript/TypeScript
            • Share code between iOS/Android
            • Good performance, large community
            • Used by Facebook, Instagram, Uber
            
            **Flutter (Google):**
            • Use Dart language
            • Single codebase for iOS/Android
            • Fast rendering, growing popularity
            • Great for custom UIs
            
            **Ionic:**
            • Web technologies (HTML, CSS, JS)
            • Good for simple apps
            • Easy web developer transition
            
            **📊 Decision Matrix:**
            • **Performance needed?** → Native
            • **Budget/time limited?** → Cross-platform
            • **Team has web skills?** → React Native/Ionic
            • **Want cutting-edge UI?** → Flutter
            • **iOS only?** → Swift/SwiftUI
            
            **🎯 My Recommendation:**
            • **New to mobile:** Start with SwiftUI (iOS) or Flutter
            • **Web developer:** Try React Native
            • **Performance critical:** Go native
            
            What's your experience level and target platform?
            """
        }
        
        return """
        🚀 **App Development Strategy**
        
        **🎯 Planning Phase:**
        • Define your target audience
        • Research competitors
        • Create user stories and wireframes
        • Choose your tech stack
        
        **🏗️ Development Phases:**
        1. **MVP (Minimum Viable Product)** - Core features only
        2. **User feedback** - Test with real users
        3. **Iterate and improve** - Add features based on feedback
        4. **Scale and optimize** - Performance and new features
        
        **📱 Platform Considerations:**
        • **iOS:** Premium users, higher revenue per user
        • **Android:** Larger market share, more diverse audience
        • **Web:** Easiest to distribute, cross-platform
        
        **💰 Monetization Options:**
        • **Freemium** - Free with premium features
        • **Subscription** - Recurring revenue
        • **One-time purchase** - Simple, upfront payment
        • **Ads** - Revenue from user engagement
        
        **🛠️ Essential Tools:**
        • **Design:** Figma, Sketch
        • **Development:** Xcode, VS Code, Android Studio
        • **Analytics:** Google Analytics, Mixpanel
        • **Testing:** TestFlight, Firebase
        
        What type of app are you thinking of building?
        """
    }
    
    func getUIDesignAdvice(for prompt: String, inChinese: Bool = false) -> String {
        let lowercased = prompt.lowercased()
        
        if lowercased.contains("color") || lowercased.contains("colors") {
            return """
            🎨 **UI Color Design Guide**
            
            **🎯 Color Psychology:**
            • **Blue** - Trust, stability, professionalism (Facebook, LinkedIn)
            • **Green** - Growth, nature, success (Spotify, WhatsApp)
            • **Red** - Energy, urgency, passion (YouTube, Netflix)
            • **Purple** - Creativity, luxury (Twitch, Yahoo)
            • **Orange** - Enthusiasm, friendliness (Fanta, VLC)
            
            **📐 Color Scheme Types:**
            
            **Monochromatic:**
            • Different shades of one color
            • Safe, harmonious, elegant
            • Good for minimalist designs
            
            **Complementary:**
            • Colors opposite on color wheel
            • High contrast, vibrant
            • Use sparingly for accents
            
            **Analogous:**
            • Colors next to each other on wheel
            • Natural, comfortable feeling
            • Great for backgrounds
            
            **Triadic:**
            • Three equally spaced colors
            • Vibrant but balanced
            • Use one dominant, others as accents
            
            **🛠️ Practical Tips:**
            • **60-30-10 Rule:** 60% primary, 30% secondary, 10% accent
            • **Test accessibility** - Ensure sufficient contrast
            • **Consider dark mode** - Design for both themes
            • **Use color tools:** Coolors.co, Adobe Color
            
            **📱 iOS Color Guidelines:**
            • Use system colors when possible
            • Support dynamic type sizes
            • Test in different lighting conditions
            
            What's your app's theme or industry?
            """
        }
        
        if lowercased.contains("layout") || lowercased.contains("spacing") {
            return """
            📏 **UI Layout & Spacing Guide**
            
            **🎯 Spacing Principles:**
            
            **The 8-Point Grid System:**
            • Use multiples of 8px for all spacing
            • 8px, 16px, 24px, 32px, 40px, etc.
            • Creates visual rhythm and consistency
            • Easier for developers to implement
            
            **Spacing Types:**
            • **Tight** (4-8px) - Related items
            • **Medium** (16-24px) - Different sections
            • **Loose** (32-48px) - Major content blocks
            • **Extra Loose** (64px+) - Page sections
            
            **📱 Layout Patterns:**
            
            **Z-Pattern (Web):**
            • Users scan left-to-right, top-to-bottom
            • Place important content on Z-path
            • Logo top-left, CTA top-right
            
            **F-Pattern (Text-heavy):**
            • Users read in F-shape
            • Important info in first two paragraphs
            • Use bullet points and headers
            
            **📐 Design Hierarchy:**
            1. **Primary action** - Most prominent
            2. **Secondary actions** - Less emphasis
            3. **Tertiary actions** - Minimal emphasis
            
            **🎨 Visual Weight:**
            • **Size** - Larger = more important
            • **Color** - Bright colors draw attention
            • **Contrast** - High contrast stands out
            • **Position** - Top-left gets noticed first
            
            **📱 Mobile-Specific:**
            • **Thumb-friendly zones** - Bottom half of screen
            • **Minimum touch targets** - 44px × 44px (iOS)
            • **Safe areas** - Avoid notch and home indicator
            • **One-handed use** - Important actions within reach
            
            **✨ Pro Tips:**
            • Use whitespace generously
            • Align elements to invisible grid
            • Group related items together
            • Create clear visual hierarchy
            
            Are you working on a specific layout challenge?
            """
        }
        
        if lowercased.contains("typography") || lowercased.contains("font") {
            return """
            📝 **Typography & Font Guide**
            
            **🎯 Typography Hierarchy:**
            
            **Font Sizes (iOS Guidelines):**
            • **Large Title:** 34pt - Page titles
            • **Title 1:** 28pt - Primary headings
            • **Title 2:** 22pt - Secondary headings
            • **Title 3:** 20pt - Tertiary headings
            • **Headline:** 17pt (Bold) - Important content
            • **Body:** 17pt - Main content
            • **Callout:** 16pt - Secondary content
            • **Subhead:** 15pt - Captions, labels
            • **Footnote:** 13pt - Fine print
            • **Caption:** 12pt - Image captions
            
            **📱 Font Pairing Rules:**
            
            **Safe Combinations:**
            • **Sans-serif + Serif** - Modern + traditional
            • **Different weights** - Light + Bold of same family
            • **Contrasting styles** - Geometric + humanist
            
            **Examples:**
            • Helvetica (headings) + Georgia (body)
            • Montserrat (titles) + Open Sans (text)
            • Playfair Display (headers) + Source Sans (body)
            
            **🎨 Font Characteristics:**
            
            **Sans-serif** (Clean, modern):
            • SF Pro (iOS system font)
            • Helvetica Neue
            • Roboto (Android)
            • Good for: Apps, digital interfaces
            
            **Serif** (Traditional, readable):
            • Times New Roman
            • Georgia
            • Good for: Long-form content, print
            
            **📐 Typography Best Practices:**
            • **Line height:** 1.4-1.6 times font size
            • **Line length:** 45-75 characters optimal
            • **Contrast:** 4.5:1 minimum for accessibility
            • **Alignment:** Left-align for readability
            
            **🔤 System Fonts (Recommended):**
            • **iOS:** SF Pro, SF Pro Display
            • **Android:** Roboto
            • **Web:** system-ui, -apple-system
            
            **✨ Pro Tips:**
            • Limit to 2-3 font families max
            • Use system fonts for better performance
            • Test readability on actual devices
            • Consider dynamic type support
            
            What type of content are you designing typography for?
            """
        }
        
        return """
        🎨 **UI/UX Design Fundamentals**
        
        **🎯 Core Design Principles:**
        
        **Consistency:**
        • Use same patterns throughout app
        • Consistent spacing, colors, typography
        • Follow platform guidelines (iOS HIG, Material Design)
        
        **Hierarchy:**
        • Most important elements stand out
        • Use size, color, position for emphasis
        • Clear information architecture
        
        **Accessibility:**
        • High contrast for readability
        • Large enough touch targets (44px+)
        • Support for dynamic type sizes
        • Screen reader compatibility
        
        **🚀 Design Process:**
        1. **Research** - User needs, competitors
        2. **Wireframes** - Basic layout structure
        3. **Mockups** - Visual design
        4. **Prototypes** - Interactive testing
        5. **User testing** - Validate with real users
        6. **Iterate** - Improve based on feedback
        
        **🛠️ Essential Design Tools:**
        • **Figma** - Collaborative design (recommended)
        • **Sketch** - Mac-only design tool
        • **Adobe XD** - Adobe's design platform
        • **Framer** - Advanced prototyping
        
        **📱 Platform Guidelines:**
        • **iOS:** Human Interface Guidelines
        • **Android:** Material Design
        • **Web:** Web Content Accessibility Guidelines
        
        **🎨 Design Resources:**
        • **Icons:** SF Symbols (iOS), Material Icons
        • **Colors:** System colors, accessibility-friendly palettes
        • **Fonts:** System fonts (SF Pro, Roboto)
        • **Components:** Platform-standard UI elements
        
        **✨ Quick Wins:**
        • Increase whitespace between elements
        • Use consistent spacing (8px grid)
        • Improve color contrast
        • Simplify navigation structure
        • Add loading states and error messages
        
        What specific UI challenge are you facing?
        """
    }
}