# RPT-02 HTML report: export and preview

Milestone: M5 · Depends on: RPT-01, APP-01 · Introduces: File > Report > HTML… with its progress; the report preview window

## 1. Goal

The HTML report of RPT-01 gets its two commands in the app. Export writes the report into a folder the user chooses and opens it in the browser. Preview makes the report in a folder of the app's own and shows it in a window, to look at a model as a reader will see it without writing anything the user has to clean up.

## 2. Click-through test

1. Open `native/Reference/corpus/Archisurance.archimate`.
2. Tools > Preview HTML Report. A progress sheet runs through the 17 views, then a window titled "Report Preview: Archisurance" shows the report: the model tree on the left, the model's purpose in the middle.
3. In the preview open Views and click Layered View, then an object in its picture: its page opens in the lower left. The report works as it does in a browser.
4. Rename an element in the model window, then press Reload in the preview: the new name is in the report.
5. Click a link to a web address in a documentation text, if the model has one: it opens in the default browser, not in the preview.
6. Close the preview. File > Report > HTML…, choose an empty scratch folder. The progress sheet runs and the report opens in the default browser.
7. Export to the same folder again: the app asks whether to overwrite, because the folder is not empty. Cancel leaves the folder as it is.
8. Open `native/Reference/corpus/large.archimate`, export, and press Cancel while the views are generated: the sheet closes, no browser opens, no alert.
9. In the Java app run the same two commands (Tools > Preview HTML Report, File > Report > HTML…): the same steps in the same places.

## 3. Data model

None in the model or the package. In the app:

- The preview folder: `HTMLReportPreview/<model id>/` in the app's caches folder, inside the sandbox container.
- No setting is stored.

## 4. Java reference

Checked against the baseline `04778f21a`. In `com.archimatetool.reports/src/com/archimatetool/reports/`: `html/HTMLReportExporter.java` (`export`, `preview`, `askSaveFolder`, `cleanPreviewFiles`), `html/HTMLReportHandler.java`, `html/PreviewHTMLReportHandler.java`, `html/messages.properties`, `ArchiReportsPlugin.java`; the menus in `com.archimatetool.reports/plugin.xml` and `plugin.properties`. The preview's browser is `com.archimatetool.editor.browser/src/com/archimatetool/editor/browser/BrowserEditor.java` with `BrowserEditorInput.java`.

Behaviour that must match:

- **Where the commands are.** Export is "HTML…" in the File menu's Report submenu. Preview is "Preview HTML Report" in the Tools menu and in the model tree's context menu. Both need a model. Neither has a shortcut.
- **Export.**
  - It asks for a folder, under the title "HTML Report" with the line "Choose a folder in which to generate the report."
  - A folder that has content brings the question "'…' is not empty. Are you sure you want to overwrite it?". No ends the command. A folder that does not exist is made.
  - The report is written with the index `index.html`, under a progress dialog titled "Creating Report" that shows RPT-01's steps and has Cancel.
  - Cancel ends the command without a message. What was written stays.
  - Afterwards `index.html` is opened in the system's browser.
  - An error gives a dialog "Error exporting" with the error's message.
- **Preview.**
  - The report is written into a folder in the app's own data, with the index named `preview-<model id>.html`, under the same progress dialog.
  - It is shown in a browser inside the app, titled "Report Preview: " and the model's name. A preview that is already open is loaded again.
  - The preview browser runs the report's scripts.
  - The preview files are deleted when the app quits.

Different on purpose:

- The export folder comes from an open panel (D-11). The Java app remembers the last folder; we leave where the panel starts to the system.
- The Java preview is a tab among the views of the one window. Ours is a window per model (D-7): one model, one preview window, which comes to the front when the command is given again.
- The Java app keeps one preview folder for all models and empties it on quit. We keep one folder per model and remove it when its preview window closes.
- The Java preview browser can go to any web address. Ours shows only the report: a link to a web address opens in the default browser, because the app has no network access (D-11).
- Reload makes the report again from the model as it is now. In the Java app that takes giving the command again.

## 5. UI on macOS

**Skills:** load `swiftui-pro` and `apple-hig` before building or reviewing this UI, `ios-accessibility` for VoiceOver and keyboard use, and `ios-localization` for the String Catalog work (CLAUDE.md).

- File > Report > HTML… and Tools > Preview HTML Report; the preview is also in the tree's context menu. The Report submenu is made here.
- **Export.** An open panel that chooses a folder and can make one, with the message "Choose a folder in which to generate the report." A standard alert before writing into a folder that is not empty. Then a sheet on the document window with a progress bar, the current step as text and Cancel. The generator runs off the main thread, so the app does not hang. On success the index page opens in the default browser. An error gives a standard alert, "Error exporting" and the message.
- **Preview.** The same sheet, then a window that holds the system's web view and nothing else. Its toolbar has Reload. Closing the window removes the preview folder; so does closing the model.
- The web view is given read access to the preview folder only. The report needs no network: every file is local.
- If the web view blocks scripts between the report's frames for files on disk, the preview folder is served to it through the web view's own URL scheme handler instead. If it cannot show local pages at all without the network client entitlement, stop and ask the owner.
- The pages inside the web view are the report's own. They are reachable with VoiceOver and the keyboard as web content is, and ⌘+ and ⌘− zoom them.

## 6. Automation

None here. CLI-02 adds `--html.createReport`, which calls RPT-01's generator directly.

## 7. File compatibility

- Reads the open model and does not change it. A preview or an export does not mark the document as changed.
- Export writes RPT-01's folder where the user chose. Preview writes it inside the sandbox container and removes it again.
- No package is added: the web view is part of macOS.

## 8. Localization

The two menu items, the open panel's message, the overwrite question, the sheet's title "Creating Report", "Error exporting", Reload and the preview window's title. The step texts are RPT-01's.

## 9. Tests

- **L1 Unit.** The Java project has no tests for these commands. Ours: the preview folder's path for a model, and that it is removed; that a non-empty folder is detected.
- **L2 Parity.** None of its own: what is written is RPT-01's and is compared there.
- **L3 UI.** The preview window opens for a test model, its title names the model, and its web view shows the model's name. The export writes `index.html` into a folder in the test's container and asks before writing there a second time. Cancel during a long export closes the sheet. The accessibility audit of the progress sheet and of the preview window's own controls, in the light and the dark appearance. The report's pages are web content and are not audited here.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
