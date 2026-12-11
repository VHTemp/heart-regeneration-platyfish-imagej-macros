# ImageJ/Fiji macros – platyfish and swordtail heart regeneration

These macros are associated with the publication:

> Hisler et al. "The livebearers platyfish and swordtails partially regenerate their hearts with persistent scarring".

They are shared as they were used, for transparency and reproducibility. A cleaner and more robust version is currently in production.

## Content

| File | Purpose |
|---|---|
| `Macro_colocalization_analysis_V2.ijm` | Colocalization analysis of up to four fluorescence channels (thresholded masks, particle counting per region). |
| `Macro_measure_area_proteins_V2.ijm` | Measurement of the stained area (area fraction) of protein markers per region. |
| `Macro_protein_area_analysis_final_v10.ijm` | Main macro of the ColArea2D tool: batch analysis of a folder of images, definition of the zones of interest (injury, remote, peri-injury, etc.), segmentation of the particles of interest (threshold or Weka) and readout per zone (surface area or colocalization). |
| `ColArea2D/function/setWindowsLocation.ijm` | Helper: functions to place the Fiji windows (B&C, Threshold, Log, ROI Manager) on the screen. |
| `ColArea2D/function/DrawAreaOfInterest.ijm` | Helper: control image of the zones of interest (outline and name of each zone) and area of each zone. |
| `ColArea2D/function/MakeReadoutColoc.ijm` | Helper: colocalization readout of one zone (particles of the main channel positive for each other channel and each combination of channels). |
| `ColArea2D/function/setBlindnessColor.ijm` | Helper: returns colours from the colour-blind-friendly palette. |
| `ColArea2D/color/Blindness_color.csv` | Colour-blind-friendly palette (14 colours, name; R; G; B; HEX). |

Each macro starts with a header describing what it does, its inputs and its outputs.

## Requirements

- Fiji/ImageJ 1.54e or later.
- For `Macro_protein_area_analysis_final_v10.ijm` only:
  - the `ColArea2D` folder installed in `Fiji.app` (see below);
  - Trainable Weka Segmentation (bundled with Fiji), only if a channel uses `segmentation = "Weka"`;
  - Calculator Plus, only if a channel uses `by_blurring = "yes"`.

## Installation of ColArea2D

Copy the whole `ColArea2D` folder into the Fiji installation folder, so that the files are found at:

```
Fiji.app/
└── ColArea2D/
    ├── function/
    │   ├── setWindowsLocation.ijm
    │   ├── DrawAreaOfInterest.ijm
    │   ├── MakeReadoutColoc.ijm
    │   └── setBlindnessColor.ijm
    └── color/
        └── Blindness_color.csv
```

The macros find these files from the Fiji installation folder (`getDirectory("imagej")`): do not rename the folders or the files. The main macro (`Macro_protein_area_analysis_final_v10.ijm`) can be stored anywhere.

## Usage

### `Macro_colocalization_analysis_V2.ijm` and `Macro_measure_area_proteins_V2.ijm`

1. Open a multichannel image in Fiji (one channel per slice).
2. Open the macro (`Plugins > Macros > Edit...` or drag the file into Fiji).
3. Edit the parameters at the top of the file (image name, channel names, brightness, blur, region names, etc.).
4. Run the macro. Choose the output folder when asked (or set `folder` in the area macro).
5. Follow the on-screen prompts to check the contrast and threshold and to draw the regions of interest.

Results (tables, masks, ROIs and images) are saved in a sub-folder of the chosen output folder.

### `Macro_protein_area_analysis_final_v10.ijm` (ColArea2D)

1. Put the images to analyse in one input folder (one multichannel image per file). The macro opens every file of this folder in turn.
2. Open the macro in Fiji and edit the parameters at the top of the file:
   - `outputFolderName`, `input` and `output` (paths with `\\` between folders and at the end; leave `""` to choose the folders when the macro starts);
   - image options (`switch8bit`, `save_raw_image`, `adjust_Blur`, `doSegmentationZOI`);
   - type of analysis: `surfaceArea = "yes"` **or** `colocalization = "yes"` (not both), with `coefColoc`, the minimal overlap in %, for the colocalization;
   - how the zones of interest are defined: `Injury_Remote`, `automated_Remote_Injury_Periinjury`, `automated_Remote_Injury_PeriInjury_PeriRemote`, `AutoWholeSectionDef` or manual annotation, and `radius_circle` for the peri-injury zones;
   - for each channel (C1 to C4): name, brightness, colour, particle size and circularity limits, segmentation method (`Threshold` or `Weka`, with `modelPath` for Weka), background subtraction, blur, watershed, `main_mask` (colocalization only), and whether the channel is segmented (`doSegmentationPOI`) and analysed (`doAnalysis`).
3. Run the macro and follow the on-screen prompts: choose whether to analyse each image, draw the section and the wound, check the zones, the thresholds and the control montages (`_ROIcheck`). The analysis of an image can be restarted from the beginning at the montage check.

Results are saved in `<output>/<outputFolderName>/`:

| Location | Files |
|---|---|
| `<image name>/` | `<image>_ZoneOfInterest.jpeg` (zones of interest), `RoiSet.zip` (zones), `Mask_*.tif`, `RawImage_*.tif`, particle ROIs (`<image>_<channel>_<zone>.zip`), `*_ROIcheck.tif` (control montages), `colocIm_*.tif` (colocalization images) |
| `Result/` | `AOI_area_*.csv` (area of each zone); surface area: `Summary_*.csv`, `single_element_measure_*.csv`; colocalization: `NbrOf_table*.csv`, `single_element_measure_*_coloc_*.csv`, `colocalization_*.csv` |

## Colour palette

`Blindness_color.csv` is read line by line, its first line being the column names: keep it as it is (no comment lines). It holds 14 colours, so at most 14 zones of interest can be drawn with distinct colours.

## License

MIT, see the `LICENSE` file.
