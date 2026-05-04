import WidgetKit
import SwiftUI

@main
struct CalmNowWidgetBundle: WidgetBundle {
    var body: some Widget {
        PanicSOSWidget()
        DailyCheckInWidget()
        #if canImport(ActivityKit)
        BreathingLiveActivity()
        #endif
    }
}
