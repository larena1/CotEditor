//
//  EditorTextView+WholeLines.swift
//
//  CotEditor
//  https://coteditor.com
//
//  Created by larena1 on 2026-12-20.
//
//  ---------------------------------------------------------------------------
//
//  © 2026 larena1
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  https://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

import AppKit
import LineEnding
import StringUtils

extension NSPasteboard.PasteboardType {

    /// Marker for text copied or cut as whole lines without selection; pasted above the current line.
    static let wholeLines = NSPasteboard.PasteboardType("com.coteditor.CotEditor.whole-lines")
}


extension EditorTextView {

    /// Writes the whole lines intersecting the given ranges to the general pasteboard.
    ///
    /// - Parameter ranges: The ranges whose lines should be written.
    /// - Returns: `false` if there was no line to write; otherwise, `true`.
    func writeWholeLines(for ranges: [NSRange]) -> Bool {

        let string = self.string as NSString
        let lineRanges = string.lineRanges(for: ranges)

        guard !lineRanges.isEmpty else { return false }

        var text = lineRanges.map(string.substring(with:)).joined()

        // add line break if the last line has none, so that the text pastes as a whole line
        if text.last?.isNewline != true {
            text += self.lineEnding.string
        }

        let pboard = NSPasteboard.general
        pboard.clearContents()
        pboard.declareTypes([.string, .wholeLines], owner: nil)
        pboard.setString(text, forType: .string)
        pboard.setData(Data(), forType: .wholeLines)

        return true
    }
}
