# OnboardFlipper

iOS app for photographing pinball tables, classifying them with a Core ML model, and exporting labeled training data to retrain the model on Mac.

## Workflow

1. **Capture** — Point camera at a pinball table, snap a photo. The camera defaults to a slow shutter (1/30s minimum) to avoid flickering on DMD/LED displays; tap the exposure toggle (upper-left) to switch to auto-exposure for monitor-based tables. The app runs the photo through `PinballClassifier.mlmodel` and shows the prediction with confidence scores. Tap "Show Heatmap" to see which regions of the photo drove the classification. Confirm or correct the label, then save.
2. **Collection** — Browse saved captures grouped by table. Export a training bundle (photos + `labels.csv`) via the share sheet. Tap the chart icon to view model accuracy trends (correction rate and confidence) across model versions.
3. **Hunt** — Placeholder tab (checklist cleared, available for future reuse).

## Retraining the Model

1. Open Collection tab, tap the export button
2. AirDrop/share the bundle to your Mac
3. Open CreateML, drag in the exported folder
4. Train, then replace `PinballClassifier.mlmodel` in the project root and the `OnboardFlipper/` source folder
5. Bump `ClassifierService.modelVersion` so new captures are tagged with the new version
6. Build and run — check the accuracy chart in Collection to compare versions

## Project Structure

```
OnboardFlipper/
├── Models/
│   └── Capture.swift              # SwiftData model (photo, label, confidence, correction tracking)
├── Services/
│   ├── ClassifierService.swift    # Core ML + Vision inference
│   ├── CollectionService.swift    # SwiftData bulk operations
│   ├── ExportService.swift        # Bundle photos + labels.csv for Mac training
│   ├── HeatmapService.swift       # Occlusion sensitivity heatmap overlay
│   └── ModelStatsService.swift    # Per-version accuracy stats (correction rate, confidence)
├── Views/
│   ├── CaptureTab/                # Camera, result display, heatmap, table picker
│   ├── CollectionTab/             # Grouped photo browser, export, accuracy chart
│   └── HuntTab/                   # Placeholder (cleared for future reuse)
├── ContentView.swift              # Tab bar (Capture, Collection, Hunt)
└── OnboardFlipperApp.swift        # App entry, SwiftData container setup
```

## Testing

- `--seed-test-data` launch arg creates in-memory SwiftData store with sample captures (used by UI tests)
- Unit tests cover Capture model, ClassifierService, CollectionService, ExportService, CameraManager, HeatmapService, ModelStatsService
- UI tests cover Collection export button responsiveness and clear confirmation
