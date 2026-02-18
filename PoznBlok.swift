import Cocoa

// MARK: - Tab Data

class TabData {
    var text: String = ""
    var fileURL: URL?
    var undoManager: UndoManager = UndoManager()

    var title: String {
        if let url = fileURL {
            return url.deletingPathExtension().lastPathComponent
        }
        return "Bez nazvu"
    }
}

// MARK: - AppDelegate

class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var textView: NSTextView!
    var scrollView: NSScrollView!
    var tabBar: NSView!
    var addButton: NSButton!
    var tabButtons: [NSButton] = []
    var closeButtons: [NSButton] = []

    var tabs: [TabData] = []
    var activeTabIndex: Int = 0

    let maxTabs = 4

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupWindow()
        setupMenu()
        addNewTab()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        window.makeFirstResponder(textView)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    // MARK: - Window Setup

    private func setupWindow() {
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 800, height: 600)
        let windowWidth: CGFloat = 700
        let windowHeight: CGFloat = 500
        let windowX = screenFrame.midX - windowWidth / 2
        let windowY = screenFrame.midY - windowHeight / 2

        window = NSWindow(
            contentRect: NSRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "PoznBlok"
        window.minSize = NSSize(width: 400, height: 300)

        let contentView = NSView(frame: window.contentView!.bounds)
        contentView.autoresizingMask = [.width, .height]
        window.contentView = contentView

        // Tab bar
        let tabBarHeight: CGFloat = 36
        tabBar = NSView(frame: NSRect(x: 0, y: contentView.bounds.height - tabBarHeight, width: contentView.bounds.width, height: tabBarHeight))
        tabBar.autoresizingMask = [.width, .minYMargin]
        tabBar.wantsLayer = true
        tabBar.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        contentView.addSubview(tabBar)

        // Bottom border for tab bar
        let borderView = NSView(frame: NSRect(x: 0, y: 0, width: tabBar.bounds.width, height: 1))
        borderView.autoresizingMask = [.width]
        borderView.wantsLayer = true
        borderView.layer?.backgroundColor = NSColor.separatorColor.cgColor
        tabBar.addSubview(borderView)

        // "+" button
        addButton = NSButton(frame: NSRect(x: 4, y: 4, width: 28, height: 28))
        addButton.bezelStyle = .inline
        addButton.title = "+"
        addButton.font = NSFont.systemFont(ofSize: 18, weight: .light)
        addButton.target = self
        addButton.action = #selector(addTabClicked)
        addButton.isBordered = true
        tabBar.addSubview(addButton)

        // Text area
        scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: contentView.bounds.width, height: contentView.bounds.height - tabBarHeight))
        scrollView.autoresizingMask = [.width, .height]
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        contentView.addSubview(scrollView)

        textView = NSTextView(frame: scrollView.bounds)
        textView.autoresizingMask = [.width]
        textView.isEditable = true
        textView.isSelectable = true
        textView.allowsUndo = true
        textView.isRichText = false
        textView.font = NSFont(name: "Menlo", size: 14) ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = NSColor.textColor
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.insertionPointColor = NSColor.textColor
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.textContainerInset = NSSize(width: 8, height: 8)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: scrollView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        textView.delegate = self

        scrollView.documentView = textView
    }

    // MARK: - Tab Management

    private func addNewTab() {
        guard tabs.count < maxTabs else { return }
        let tab = TabData()
        tabs.append(tab)
        switchToTab(index: tabs.count - 1)
        rebuildTabBar()
    }

    private func switchToTab(index: Int) {
        guard index >= 0 && index < tabs.count else { return }

        // Save current tab state
        if activeTabIndex < tabs.count {
            tabs[activeTabIndex].text = textView.string
        }

        activeTabIndex = index
        let tab = tabs[index]

        // Restore tab state
        textView.string = tab.text
        textView.undoManager?.removeAllActions()

        updateWindowTitle()
        rebuildTabBar()
        window.makeFirstResponder(textView)
    }

    private func closeTab(index: Int) {
        guard tabs.count > 1 else { return }

        let tab = tabs[index]
        if !tab.text.isEmpty {
            let alert = NSAlert()
            alert.messageText = "Zavrit zalozku"
            alert.informativeText = "Chces ulozit \"\(tab.title)\" pred zavrenim?"
            alert.addButton(withTitle: "Ulozit")
            alert.addButton(withTitle: "Neukladat")
            alert.addButton(withTitle: "Zrusit")
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                switchToTab(index: index)
                saveDocument()
            } else if response == .alertThirdButtonReturn {
                return
            }
        }

        tabs.remove(at: index)
        if activeTabIndex >= tabs.count {
            activeTabIndex = tabs.count - 1
        } else if activeTabIndex > index {
            activeTabIndex -= 1
        } else if activeTabIndex == index {
            activeTabIndex = min(index, tabs.count - 1)
        }

        let tab2 = tabs[activeTabIndex]
        textView.string = tab2.text
        updateWindowTitle()
        rebuildTabBar()
        window.makeFirstResponder(textView)
    }

    private func rebuildTabBar() {
        // Remove old tab buttons
        for btn in tabButtons { btn.removeFromSuperview() }
        for btn in closeButtons { btn.removeFromSuperview() }
        tabButtons.removeAll()
        closeButtons.removeAll()

        let tabStartX: CGFloat = 38
        let tabWidth: CGFloat = 150
        let tabHeight: CGFloat = 28
        let tabY: CGFloat = 4
        let gap: CGFloat = 4

        for (i, tab) in tabs.enumerated() {
            let x = tabStartX + CGFloat(i) * (tabWidth + gap)

            let btn = NSButton(frame: NSRect(x: x, y: tabY, width: tabWidth - 24, height: tabHeight))
            btn.bezelStyle = .inline
            btn.title = tab.title
            btn.font = NSFont(name: "Menlo", size: 11) ?? NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
            btn.tag = i
            btn.target = self
            btn.action = #selector(tabClicked(_:))
            btn.isBordered = true
            btn.contentTintColor = (i == activeTabIndex) ? NSColor.controlAccentColor : NSColor.secondaryLabelColor

            if i == activeTabIndex {
                btn.wantsLayer = true
                btn.layer?.backgroundColor = NSColor.controlAccentColor.withAlphaComponent(0.15).cgColor
                btn.layer?.cornerRadius = 6
            }

            tabBar.addSubview(btn)
            tabButtons.append(btn)

            // Close "x" button
            if tabs.count > 1 {
                let closeBtn = NSButton(frame: NSRect(x: x + tabWidth - 24, y: tabY, width: 24, height: tabHeight))
                closeBtn.bezelStyle = .inline
                closeBtn.title = "x"
                closeBtn.font = NSFont.systemFont(ofSize: 10)
                closeBtn.tag = i
                closeBtn.target = self
                closeBtn.action = #selector(closeTabClicked(_:))
                closeBtn.isBordered = false
                closeBtn.contentTintColor = NSColor.tertiaryLabelColor
                tabBar.addSubview(closeBtn)
                closeButtons.append(closeBtn)
            }
        }

        // Show/hide "+" button
        addButton.isHidden = tabs.count >= maxTabs
        addButton.isEnabled = tabs.count < maxTabs
    }

    private func updateWindowTitle() {
        let tab = tabs[activeTabIndex]
        if let url = tab.fileURL {
            window.title = "PoznBlok - \(url.lastPathComponent)"
        } else {
            window.title = "PoznBlok"
        }
    }

    // MARK: - Tab Actions

    @objc func addTabClicked() {
        // Save current text first
        if activeTabIndex < tabs.count {
            tabs[activeTabIndex].text = textView.string
        }
        addNewTab()
    }

    @objc func tabClicked(_ sender: NSButton) {
        switchToTab(index: sender.tag)
    }

    @objc func closeTabClicked(_ sender: NSButton) {
        // Save current text first
        if activeTabIndex < tabs.count {
            tabs[activeTabIndex].text = textView.string
        }
        closeTab(index: sender.tag)
    }

    // MARK: - Menu Setup

    private func setupMenu() {
        let mainMenu = NSMenu()

        // App menu
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "O PoznBlok", action: #selector(showAbout), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Ukoncit PoznBlok", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        // File menu
        let fileMenuItem = NSMenuItem()
        let fileMenu = NSMenu(title: "Soubor")
        fileMenu.addItem(withTitle: "Nova zalozka", action: #selector(addTabClicked), keyEquivalent: "t")
        fileMenu.addItem(withTitle: "Novy text", action: #selector(newDocument), keyEquivalent: "n")
        fileMenu.addItem(NSMenuItem.separator())
        fileMenu.addItem(withTitle: "Ulozit", action: #selector(saveDocument), keyEquivalent: "s")

        let saveAsItem = NSMenuItem(title: "Ulozit jako...", action: #selector(saveDocumentAs), keyEquivalent: "S")
        saveAsItem.keyEquivalentModifierMask = [.command, .shift]
        fileMenu.addItem(saveAsItem)

        fileMenuItem.submenu = fileMenu
        mainMenu.addItem(fileMenuItem)

        // Edit menu
        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "Upravit")
        editMenu.addItem(withTitle: "Zpet", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Znovu", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(withTitle: "Vystrihnout", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Kopirovat", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Vlozit", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Vybrat vse", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)

        NSApplication.shared.mainMenu = mainMenu
    }

    // MARK: - Actions

    @objc func showAbout() {
        let alert = NSAlert()
        alert.messageText = "PoznBlok"
        alert.informativeText = "Jednoduchy poznamkovy blok.\nUlozi jako .md a zkopiruje soubor do schranky.\nMax 4 zalozky."
        alert.alertStyle = .informational
        alert.runModal()
    }

    @objc func newDocument() {
        let tab = tabs[activeTabIndex]
        if !tab.text.isEmpty {
            let alert = NSAlert()
            alert.messageText = "Novy dokument"
            alert.informativeText = "Chces ulozit aktualni text pred vytvorenim noveho?"
            alert.addButton(withTitle: "Ulozit")
            alert.addButton(withTitle: "Neukladat")
            alert.addButton(withTitle: "Zrusit")
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                saveDocument()
            } else if response == .alertThirdButtonReturn {
                return
            }
        }
        textView.string = ""
        tabs[activeTabIndex].text = ""
        tabs[activeTabIndex].fileURL = nil
        updateWindowTitle()
        rebuildTabBar()
    }

    @objc func saveDocument() {
        tabs[activeTabIndex].text = textView.string
        if let url = tabs[activeTabIndex].fileURL {
            writeToFile(url: url)
        } else {
            saveDocumentAs()
        }
    }

    @objc func saveDocumentAs() {
        tabs[activeTabIndex].text = textView.string
        let savePanel = NSSavePanel()
        savePanel.title = "Ulozit poznamku"
        savePanel.allowedContentTypes = [.init(filenameExtension: "md")!]
        savePanel.nameFieldStringValue = "poznamka.md"
        savePanel.directoryURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first
        savePanel.canCreateDirectories = true

        let response = savePanel.runModal()
        if response == .OK, let url = savePanel.url {
            writeToFile(url: url)
            tabs[activeTabIndex].fileURL = url
            rebuildTabBar()
        }
    }

    private func writeToFile(url: URL) {
        do {
            let content = tabs[activeTabIndex].text
            try content.write(to: url, atomically: true, encoding: .utf8)

            // Copy file to clipboard (as a file, like Cmd+C in Finder)
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.writeObjects([url as NSURL])

            updateWindowTitle()

            // Brief visual confirmation
            let originalTitle = window.title
            window.title = "\(originalTitle) [Ulozeno + zkopirovano]"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                self?.updateWindowTitle()
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Chyba pri ukladani"
            alert.informativeText = error.localizedDescription
            alert.alertStyle = .critical
            alert.runModal()
        }
    }
}

// MARK: - NSTextViewDelegate

extension AppDelegate: NSTextViewDelegate {
    func textDidChange(_ notification: Notification) {
        if activeTabIndex < tabs.count {
            tabs[activeTabIndex].text = textView.string
        }
    }
}

// MARK: - Main

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
