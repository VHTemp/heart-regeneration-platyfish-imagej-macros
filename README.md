# ImageJ/Fiji macros – platyfish and swordtail heart regeneration

These macros are associated with the publication:

> Hisler et al. "The livebearers platyfish and swordtails partially regenerate their hearts with persistent scarring".

They are the versions used to generate the results of the paper and are shared for transparency and reproducibility. A cleaner and more robust version is currently in production.

## Content

| File | Purpose |
|---|---|
| `Macro_colocalization_analysis_V2.ijm` | Colocalization analysis of up to four fluorescence channels (thresholded masks, particle counting per region). |
| `Macro_measure_area_proteins_V2.ijm` | Measurement of the stained area (area fraction) of protein markers per region. |

## Requirements

- Fiji/ImageJ 1.54e or later.

## Usage

1. Open a multichannel image in Fiji (one channel per slice).
2. Open the macro (`Plugins > Macros > Edit...` or drag the file into Fiji).
3. Edit the parameters at the top of the file (image name, channel names, brightness, blur, region names, etc.).
4. Run the macro. Choose the output folder when asked (or set `folder` in the area macro).
5. Follow the on-screen prompts to check the contrast and threshold and to draw the regions of interest.

Results (tables, masks, ROIs and images) are saved in a sub-folder of the chosen output folder.

## License

MIT, see the `LICENSE` file.
