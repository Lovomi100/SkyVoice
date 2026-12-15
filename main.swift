import Cocoa
import Carbon
import ServiceManagement

let target = "com.openai.sky.dive"
let prefs = UserDefaults.standard
let keys = [13:105,14:107,15:113,16:106,17:64,18:79,19:80,20:90,5:96,6:97,7:98,8:100,9:101,10:109,11:103,12:111,1:122,2:120,3:99,4:118]
func readAX(_ e:AXUIElement,_ k:String)->CFTypeRef? {
    var v:CFTypeRef?
    guard AXUIElementCopyAttributeValue(e,k as CFString,&v) == .success else {return nil}
    return v
}
func children(_ e:AXUIElement)->[AXUIElement] { readAX(e,"AXChildren") as? [AXUIElement] ?? [] }
func title(_ e:AXUIElement)->String {readAX(e,"AXTitle") as? String ?? ""}
func session(_ app:NSRunningApplication)->[String:AXUIElement] {
    guard app.bundleIdentifier == target, !app.isTerminated else {return [:]}
    let root = AXUIElementCreateApplication(app.processIdentifier)
    AXUIElementSetMessagingTimeout(root,0.35)
    guard let bar = readAX(root,"AXMenuBar"),
          let s = children(bar as! AXUIElement).first(where:{title($0)=="Session"}),
          let menu = children(s).first else {return [:]}
    var result = [String:AXUIElement]()
    for item in children(menu) {result[title(item)] = item}
    return result
}
func press(_ m:[String:AXUIElement],_ key:String)->Bool {
    guard let e=m[key], (readAX(e,"AXEnabled") as? Bool) != false else {return false}
    return AXUIElementPerformAction(e,"AXPress" as CFString) == .success
}
func running()->NSRunningApplication? {NSRunningApplication.runningApplications(withBundleIdentifier:target).first}
func later(_ t:Double,_ block:@escaping ()->Void){ DispatchQueue.main.asyncAfter(deadline:.now()+t,execute:block) }
enum Mode {case off,on,unknown}
func mode(_ m:[String:AXUIElement])->Mode {
    if m["Stop Voice"] != nil {return .on}
    if m["Start Voice"] != nil {return .off}
    return .unknown
}
struct Countdown {
    var end:Date?
    mutating func expired(now:Date, minutes:Int, active:Bool, idle:Bool)->Bool {
        if minutes <= 0 || idle {end=nil;return false}
        guard active else {return false}
        if end == nil {end=now.addingTimeInterval(Double(minutes*60))}
        return now >= end!
    }
}
class Sky:NSObject,NSApplicationDelegate,NSMenuDelegate {
    var status:NSStatusItem!
    var hot:EventHotKeyRef?
    var number=prefs.integer(forKey:"key")
    var mins=(prefs.object(forKey:"minutes") as? Int) ?? 5
    var clock=Countdown()
    var retryAfter=Date.distantPast
    var deadline:Date? {get {clock.end} set {clock.end=newValue}}
    var needsHide=false, retried=false
    var busy=false, issue="", last="", registered=false
    var started=Date.distantPast
    var panel:NSPanel?
    var label:NSTextField?
    var known=Mode.unknown
    func applicationDidFinishLaunching(_ n:Notification){
        if keys[number]==nil {number=13}
        status=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
        let menu=NSMenu();menu.delegate=self;status.menu=menu
        var event=EventTypeSpec(eventClass:OSType(kEventClassKeyboard),eventKind:UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(),{_,ev,_ in
            var id=EventHotKeyID()
            guard let ev=ev,GetEventParameter(ev,EventParamName(kEventParamDirectObject),EventParamType(typeEventHotKeyID),nil,MemoryLayout<EventHotKeyID>.size,nil,&id)==noErr,id.signature==0x53564B59 else{return OSStatus(eventNotHandledErr)}
            DispatchQueue.main.async {sky.toggle()}
            return noErr
        },1,&event,nil,nil)
        bind(number)
        refresh()
        if !AXIsProcessTrusted() || !registered {settings()}
        let timer=Timer(timeInterval:1,repeats:true){_ in self.refresh()}
        RunLoop.main.add(timer,forMode:.common)
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool {settings();return true}
    func applicationWillTerminate(_ n:Notification){if let h=hot {UnregisterEventHotKey(h)}}
    func bind(_ num:Int){
        guard let code=keys[num] else{return}
        if registered && num==number {return}
        var next:EventHotKeyRef?
        let r=RegisterEventHotKey(UInt32(code),0,EventHotKeyID(signature:0x53564B59,id:UInt32(num)),GetApplicationEventTarget(),0,&next)
        if r==noErr {
            if let h=hot {UnregisterEventHotKey(h)}
            hot=next;number=num;registered=true;prefs.set(num,forKey:"key");issue=""
        } else {issue="F\(num) ist belegt. Alten Helfer beenden und erneut verbinden."}
    }
    func refresh(){
        if !registered {bind(number)}
        let allowed=AXIsProcessTrusted()
        if !busy {
            let app=running()
            let m=allowed ? app.map(session) ?? [:] : [:]
            known=app == nil ? .off : mode(m)
            let active=known == .on
            let idle=known == .off
            let now=Date()
            if clock.expired(now:now,minutes:mins,active:active,idle:idle),now>=retryAfter {
                retryAfter=now.addingTimeInterval(2)
                let ok=press(m,"Stop Voice")
                if !ok && issue.isEmpty {issue="Abschalten fehlgeschlagen. Bitte Skydive prüfen.";NSSound.beep()}
                if ok {last="Timer abgelaufen · Zuhören gestoppt"}
            }
        }
        let info = !allowed ? "Bedienungshilfen erforderlich" : busy ? "Schalte um …" : known == .on ? "Sprachmodus aktiv" : known == .off ? "Sprachmodus aus" : "Skydive-Status unbekannt"
        let count=deadline.map{String(format:"%d:%02d",max(0,Int(ceil($0.timeIntervalSinceNow)))/60,max(0,Int(ceil($0.timeIntervalSinceNow)))%60)}
        let text="F\(number) \(registered ? "verbunden" : "nicht verbunden") · "+info+" · "+(count ?? (mins>0 ? "\(mins) Min." : "Timer aus"))
        let image=NSImage(systemSymbolName: known == .on ? "waveform.circle.fill" : (!allowed || !registered || !issue.isEmpty || known == .unknown ? "exclamationmark.triangle" : "mic.slash"),accessibilityDescription:"SkyVoice")
        status.button?.image=image
        status.button?.contentTintColor=known == .on ? .systemOrange : nil
        status.button?.toolTip="SkyVoice · "+text
        label?.stringValue=[text,issue,last,SMAppService.mainApp.status == .enabled ? "Anmeldestart aktiv" : "Anmeldestart aus"].filter{!$0.isEmpty}.joined(separator:"\n")
    }
    @objc func permit(){
        _=AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt":true] as CFDictionary)
    }
    @objc func settings(){
        if panel==nil {
            let p=NSPanel(contentRect:NSMakeRect(0,0,490,210),styleMask:[.titled,.closable],backing:.buffered,defer:false)
            let quitButton=NSButton(title:"SkyVoice beenden",target:self,action:#selector(quit))
            quitButton.frame=NSRect(x:15,y:160,width:155,height:32);p.contentView?.addSubview(quitButton)
            let loginButton=NSButton(title:"Anmeldestart umschalten",target:self,action:#selector(login))
            loginButton.frame=NSRect(x:190,y:160,width:236,height:32);p.contentView?.addSubview(loginButton)
            p.title="SkyVoice · Einrichtung";p.isReleasedWhenClosed=false;p.center()
            let l=NSTextField(wrappingLabelWithString:"");l.frame=NSRect(x:20,y:60,width:450,height:80);p.contentView?.addSubview(l);label=l
            for (i,pair) in [("Zugriff erlauben",#selector(permit)),("Sprache testen",#selector(toggle)),("Schließen",#selector(closePanel))].enumerated(){
                let b=NSButton(title:pair.0,target:self,action:pair.1);b.frame=NSRect(x:12+i*155,y:15,width:150,height:34);p.contentView?.addSubview(b)
            }
            panel=p
        }
        refresh();panel?.makeKeyAndOrderFront(nil);NSApp.activate(ignoringOtherApps:true)
    }
    @objc func closePanel(){panel?.orderOut(nil)}
    @objc func toggle(){
        guard !busy,Date().timeIntervalSince(started)>0.45 else{return}
        guard AXIsProcessTrusted() else {settings();return}
        started=Date();busy=true;needsHide=false;retried=false;issue="";last="";refresh()
        if running() != nil {begin();return}
        let url=URL(fileURLWithPath:"/Applications/ChatGPT.app/Contents/Resources/Skydive.app")
        guard Bundle(url:url)?.bundleIdentifier==target else {fail("Skydive bitte einmal öffnen.");return}
        NSWorkspace.shared.openApplication(at:url,configuration:.init()){_,err in
            DispatchQueue.main.async {if err != nil {self.fail("Skydive konnte nicht starten.")} else {self.begin()}}
        }
    }
    func fail(_ msg:String){busy=false;issue=msg;NSSound.beep();settings()}
    func begin(){
        guard let app=running() else {fail("Skydive nicht erreichbar.");return}
        let m=session(app)
        switch mode(m){
        case .unknown:
            if Date().timeIntervalSince(started)>5 {fail("Session-Menü nicht erreichbar. Bitte Skydive prüfen.");return}
            later(0.1){self.begin()}
        case .on:
            needsHide = !press(m,"Stop Skydive and Hide Composer")
            if needsHide && !press(m,"Stop Voice"){fail("Bitte Mikrofon direkt in Skydive ausschalten.");return}
            verify(false)
        case .off:
            app.activate(options:[])
            if m["Show Composer"] != nil {_=press(m,"Show Composer");later(0.22){self.startVoice(app)}}
            else {startVoice(app)}
        }
    }
    func startVoice(_ app:NSRunningApplication){
        let m=session(app)
        if mode(m) == .unknown || m["Show Composer"] != nil {
            if Date().timeIntervalSince(started)<1.1 {later(0.08){self.startVoice(app)};return}
        }
        if mode(m) != .on && !press(m,"Start Voice"){fail("Sprachstart nicht verfügbar.");return}
        verify(true)
    }
    func verify(_ on:Bool){
        later(0.09){
            let m=running().map(session) ?? [:]
            if mode(m)==(on ? Mode.on : Mode.off) || (!on && running()==nil){
                if !on && self.needsHide && m["Hide Composer"] != nil {_=press(m,"Hide Composer")}
                if on && self.mins>0 {self.deadline=Date().addingTimeInterval(Double(self.mins*60))}
                self.last="Zuletzt "+(on ? "eingeschaltet" : "ausgeschaltet")+" · \(Int(Date().timeIntervalSince(self.started)*1000)) ms"
                self.busy=false;self.refresh()
            } else if on && mode(m) == .off && !self.retried && Date().timeIntervalSince(self.started)>1.35, let app=running() {
                self.retried=true
                if m["Show Composer"] != nil { _=press(m,"Show Composer") }
                later(0.22){self.startVoice(app)}
            } else if Date().timeIntervalSince(self.started)<6 {self.verify(on)}
            else {self.fail("Umschaltung unbestätigt. Bitte Mikrofon prüfen.")}
        }
    }
    func menuNeedsUpdate(_ menu:NSMenu){
        menu.removeAllItems()
        func add(_ m:NSMenu,_ text:String,_ a:Selector?,_ tag:Int=0,_ checked:Bool=false)->NSMenuItem{
            let i=m.addItem(withTitle:text,action:a,keyEquivalent:"");i.target=self;i.tag=tag;i.state=checked ? .on : .off;return i
        }
        _=add(menu,"SkyVoice · F\(number)",nil)
        _=add(menu,known == .on ? "Sitzung beenden" : "Sprachmodus starten",#selector(toggle))
        let sub=NSMenu();add(menu,"Taste auswählen",nil).submenu=sub
        for n in keys.keys.sorted(){_=add(sub,"F\(n)",#selector(changeKey(_:)),n,n==number)}
        let times=NSMenu();add(menu,"Mikrofon-Timer",nil).submenu=times
        for t in [0,5,10,15,30]{_=add(times,t==0 ? "Aus" : "\(t) Minuten",#selector(changeTime(_:)),t,t==mins)}
        _=add(menu,"Bei Anmeldung starten",#selector(login),0,SMAppService.mainApp.status == .enabled)
        _=add(menu,"Status und Einrichtung",#selector(settings))
        menu.addItem(.separator());_=add(menu,"SkyVoice beenden",#selector(quit))
    }
    @objc func changeKey(_ i:NSMenuItem){bind(i.tag);refresh();if !issue.isEmpty {settings()}}
    @objc func changeTime(_ i:NSMenuItem){mins=i.tag;prefs.set(mins,forKey:"minutes");deadline=known == .on && mins>0 ? Date().addingTimeInterval(Double(mins*60)) : nil}
    @objc func login(){
        do {let s=SMAppService.mainApp;if s.status == .enabled {try s.unregister()} else {try s.register();if s.status == .requiresApproval {SMAppService.openSystemSettingsLoginItems()}}}
        catch {issue="Anmeldestart nicht verfügbar. Bitte unter Anmeldeobjekte hinzufügen.";settings()}
    }
    @objc func quit(){NSApp.terminate(nil)}
}
let sky=Sky()
let application=NSApplication.shared
application.delegate=sky
application.run()
