import Foundation
struct Countdown {
    var end:Date?
    mutating func expired(now:Date, minutes:Int, active:Bool, idle:Bool)->Bool {
        if minutes <= 0 || idle {end=nil;return false}
        guard active else {return false}
        if end == nil {end=now.addingTimeInterval(Double(minutes*60))}
        return now >= end!
    }
}

let zero=Date()
for n in [0,5,10,15,30] {
 var clock=Countdown()
 for t in 0...1801 {
   let stop=clock.expired(now:zero.addingTimeInterval(Double(t)),minutes:n,active:true,idle:false)
   precondition(stop == (n>0 && t>=n*60))
 }
}
var clock=Countdown()
for t in 0...700 {
 let listening=t<250 || (t>=400 && t<=700)
 let stop=clock.expired(now:zero.addingTimeInterval(Double(t)),minutes:5,active:listening,idle:!listening)
 precondition(stop == (t==700))
}
print("Mikrofon-Timer: alle Zeitgrenzen, Abbruch und Neustart OK")
