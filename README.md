# Petrographic thin section segmentation and mineral composition analysis

MATLAB project that segments minerals in a thin section of Magura sandstone from polarised-light microscope photographs and calculates their area shares.

**Tools:** MATLAB, Image Processing Toolbox

## Sample

- **Rock:** Magura sandstone, formed in the Eocene and Oligocene. It forms thick beds and builds the highest peaks of the central Beskids, including Babia Góra, Pilsko and Turbacz. It is grey, with clay-siliceous or clay-calcareous cement, and contains relatively large, well-rounded quartz grains with fragments of clay shales, mica flakes and small glauconite grains.
- **Minerals analysed:** quartz (grey), glauconite (green), mica (bright interference colours)
- **Magnification:** 10×
- **Scale:** 100 µm = 180 px

## Data

The `data/` folder contains photographs of the same field of view:

- `1N_00.jpg` – plane-polarised light (one polariser)
- `XN_00.jpg`, `XN_30.jpg`, …, `XN_180.jpg` – crossed polarisers, with the microscope stage rotated by 0°, 30°, 60°, 90°, 120°, 150° and 180°
- `1N_00_scale.jpg`, `XN_00_scale.jpg` – the same images with a scale bar

Photographs taken by the author with a ZEISS Primotech microscope at AGH University of Krakow. More photographs were taken than needed, as a backup, so not all of them are used in the analysis (see Method).

## Method

1. **Choice of images.** Under crossed polarisers the brightness of an anisotropic grain changes with a period of 90°: it goes dark (extinction) four times during a full rotation of the stage. The 150° image therefore shows the same brightness pattern as the 60° image, and the 180° image the same as the 0° image. The analysis uses the plane-polarised image and the crossed-polariser images at 0°, 30°, 90°, 120° and 150°, which together cover the whole brightness cycle.
2. **Alignment.** The images taken at 30°, 90°, 120° and 150° are rotated back (`imrotate`) and shifted (`circshift`) so that they overlap the 0° image. Together with the 0° image they are stacked into a 4-D array.
3. **Analysis area.** Every rotated image loses its corners, so only the area shared by all images is analysed (about 61% of the frame), with a margin for the edges moved by the shifts. Adding images taken at further angles would make this area smaller: the 60° image alone would reduce it by about 3%.
4. **Minimum and maximum images.** For every pixel, the minimum and maximum of each RGB channel over all rotations are calculated. They show how the brightness and interference colours of each grain change as the stage rotates.
5. **Mica** shows bright, highly saturated interference colours. It is detected in the HSV version of the maximum image (saturation > 0.45, value > 0.3), combined with a brightness condition in plane-polarised light, and cleaned with `bwareaopen`, morphological closing and a median filter.
6. **Glauconite** stays green in both plane-polarised and crossed-polarised light. It is detected where the green channel dominates over red and blue in both images, and cleaned with opening, closing, removal of small objects, hole filling and a median filter.
7. **Quartz** turns from dark to bright as the stage rotates and has grey interference colours. Pixels that are at least once dark (min < 55) and once bright (max > 200), with grey colours, are used as markers. Full grains are reconstructed from bright areas in plane-polarised light (`imreconstruct`), smoothed, small holes inside grains are filled, and glauconite and mica are subtracted.
8. **Area calculation.** Pixel counts are converted to µm² using the scale bar and expressed as a percentage of the analysis area.

## Results

![Final segmentation result](figures/final_segmentation_result.png)

| Component | Area [px] | Area [µm²] | Share [%] |
|---|---:|---:|---:|
| Quartz | 1,303,016 | 402,165.43 | 67.35 |
| Glauconite | 36,805 | 11,359.57 | 1.90 |
| Mica | 68,585 | 21,168.21 | 3.55 |
| Rest of the rock / background | 526,197 | 162,406.48 | 27.20 |
| **Total** | **1,934,603** | **597,099.69** | **100.00** |

Quartz dominates the analysed area, which agrees with the description of Magura sandstone. "Rest of the rock" includes the cement, rock fragments and pores.

## Limitations

- The thresholds and the alignment shifts were tuned by hand for this particular set of photographs.
- Only the area shared by all aligned images (about 61% of the photographed field of view) is analysed, and the photographs show a single field of view, so the results describe only part of the thin section. Grains on the edge of the analysis area are cut off.

## How to run

Requirements: MATLAB R2019b or newer with the Image Processing Toolbox.

Open the project folder in MATLAB and run `thin_section_segmentation.m`. The script displays the intermediate and final segmentation figures and prints the area table in the Command Window.

```
├── thin_section_segmentation.m
└── data/
    ├── 1N_00.jpg, 1N_00_scale.jpg
    └── XN_00.jpg … XN_180.jpg, XN_00_scale.jpg
```

## Author

Karolina Kawa, Data Engineering and Analysis, AGH University of Krakow
