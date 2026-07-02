import WidgetKit
import SwiftUI

@main
struct PittoWidgetBundle: WidgetBundle {
    var body: some Widget {
        PittoLatestPhotoWidget()
        PittoLockScreenWidget()
    }
}

