/*
 * ImageJ/Fiji macro (ColArea2D, main macro): semi-automated analysis of
 * fluorescence signals per zone of a heart section - surface area of the
 * signal / particles of interest, or colocalization between channels.
 *
 * This macro is part of the code shared with the publication:
 *   Hisler et al. "The livebearers platyfish and swordtails partially
 *   regenerate their hearts with persistent scarring".
 * It is shared as is, for transparency and reproducibility.
 *
 * What it does, for every image found in the input folder:
 *   1. Opens the image and asks whether to analyse it, change the brightness,
 *      adjust the channel settings and crop it.
 *   2. (doSegmentationZOI = true) Splits the channels, names them after C1-C4
 *      and prepares each channel: background subtraction (rolling ball, or
 *      subtraction of a blurred copy), brightness/contrast, Gaussian blur.
 *      The prepared channels are merged again into an image called "init".
 *   3. Zones of interest (ZOI): the user draws the section and the wound and,
 *      depending on the options chosen at the top, the macro builds:
 *        - Injury_Remote: injury / remote (or uninjured if no injury);
 *        - automated_Remote_Injury_Periinjury: injury / periinjury / uninjured
 *          (periinjury = band of width radius_circle around the wound);
 *        - automated_Remote_Injury_PeriInjury_PeriRemote: injury / remote /
 *          peri-injury / peri-remote, from a border line drawn by the user;
 *        - AutoWholeSectionDef: whole section detected by thresholding.
 *      It saves a control image (<image>_ZoneOfInterest.jpeg, drawn by
 *      ColArea2D/function/DrawAreaOfInterest.ijm), the area of each zone
 *      (Result/AOI_area_<image>.csv) and the zones (RoiSet.zip).
 *   4. (doSegmentationPOI_Cx = true) Segmentation of the particles of interest
 *      of each channel, by global threshold (IsoData, checked by the user) or
 *      by a trained Trainable Weka Segmentation classifier (modelPath_Cx).
 *      Saves Mask_<image>_<channel>.tif.
 *   5. (doAnalysis_Cx = true) For each zone and each channel: crops the raw
 *      image and the mask to the zone (RawImage_<image>_<channel>_<zone>.tif),
 *      detects the particles within the size and circularity limits, saves
 *      them as ROIs (<image>_<channel>_<zone>.zip) and builds a control
 *      montage (<image>_<zone>_ROIcheck.tif). The user checks the montages and
 *      can restart the analysis of the image from the beginning.
 *   6. Readout:
 *        - surfaceArea = "yes": for each particle, area, mean, SD, min/max and
 *          integrated density measured on the raw image
 *          (Result/Summary_... and Result/single_element_measure_...);
 *        - colocalization = "yes": runs ColArea2D/function/MakeReadoutColoc.ijm
 *          for each zone (one channel must be set as main mask).
 *
 * Usage: edit the parameters at the top of the file (sections 1 to 7), then
 * run the macro and follow the on-screen prompts.
 *
 * Output: <output>/<outputFolderName>/<image name>/ (images, masks, ROIs)
 *         <output>/<outputFolderName>/Result/       (tables)
 *
 * Requirements:
 *   - Fiji/ImageJ 1.54e or later;
 *   - the ColArea2D folder copied into Fiji.app (this macro runs
 *     setWindowsLocation.ijm, DrawAreaOfInterest.ijm and MakeReadoutColoc.ijm
 *     from Fiji.app/ColArea2D/function/);
 *   - Trainable Weka Segmentation (bundled with Fiji), only if segmentation
 *     is "Weka";
 *   - Calculator Plus, only if by_blurring is "yes".
 *
 * License: MIT (see the LICENSE file)
 * SPDX-License-Identifier: MIT
 */

/// 1. Give names that will be used to save processed images
outputFolderName = "LPlastin";

/// 2. Give output and input pathway to find the place you want to save your data more easily
//-- Use doubme \\ between different folder and ALSO at the end
//-- Example : output = w:\\user\\folder\\analysis\\
input = "C:\\Users\\HislerV\\Desktop\\260310_LPlastin\\testImg\\"
output = "C:\\Users\\HislerV\\Desktop\\260310_LPlastin\\"


/// 3. Answer the next question by "yes" or "no"
switch8bit = "yes"
save_raw_image = "no"
adjust_Blur = "no"
doSegmentationZOI = true;

// 5. Parameter for saving result as table
format = ".csv"

// 6.1 Type of analysis
colocalization = "no"
coefColoc = 65;

surfaceArea = "yes"

/// 6.2 how to define ROI
/// Define automatically the whole section
AutoSectionDef = "no" /// Define the section automatically, make easier the process

/// Define radio for cercle to define periinjury and periremote
radius_circle = 0;

/// semi-automated	
/// for remote, injury, periinjury, periremote
automated_Remote_Injury_PeriInjury_PeriRemote = "no"

/// for injury & remote
Injury_Remote = "yes"

/// for injured, peri-injured and non-injured areas
automated_Remote_Injury_Periinjury = "no"

/// Manual: setting in case you want to annotate a specific point, distance, etc...
annotate_image_manually = "no"
manual_with_straight = "no"
manula_with_cercle = "no"
radius_circle = 100;
/// Give a name of the different crop you want to do (NOTE : I have to write the name between " " )
// exemple: name_crop = newArray("uninjured"); OR name_crop = newArray("injury","periinjury","uninjured"); OR name_crop = newArray("middle", "outside);
name_crop = newArray("uninjured");

/// Automated analysis of the entire section 
AutoWholeSectionDef = "no"
name_section = "uninjured"

// 7. Parameter for image processing
/// Indicate for each channel what is coloured, (put "False" if channel not used)
/// and approximately the min and max for the brightness parameter (this can be adjusted during acquisition).
/// the Rolling ball radius in pixels (good to clean up image to keep nuclear signal, thus use 4 or 5; write 0 if you don't want it)
/// the color you want for this channel (Red, Green, Blue, Grays (don't forget the s),  Magenta, Cyan)
//----------------------------------------------------------
C1 = "L-Plastin"
min_C1 = 0
max_C1 = 250
color_C1 = "Grays"
min_size_C1 = "7"
max_size_C1 = "50"
min_circularity_C1 = "0.00"
max_circularity_C1 = "1"

doSegmentationPOI_C1 = false;
segmentation_C1 = "Weka"; //Choose between Weka and Threshold
doAnalysis_C1 = false;

// If threshold, fill the next line
// Remove background Choose one of the two!!!!
// by using rolling ball
rolling_C1 = 50 //5
// by subtracting blurry image
by_blurring_C1 = "no"
sigma_C1 = 15

// how to perform threshold ?
threshold_C1 = "globale" //globale or local

blur_C1 = 1
watershed_C1 = "yes"

// If Weka segmentation
modelPath_C1 = "";
channelUse_C1 = "DAPI"; // Weka classifier can be trained using merge image to get like DAPI+Mef2C to be more accurate, choose another Channel (a single one), or write "none"


//If colocalization analysis, you need to choose one channel as main mask
main_mask_C1 = "no" // Write "yes" if you want to use it as the main mask. Required only for colocalization analysis (choose only one channel !!!)

//----------------------------------------------------------

//----------------------------------------------------------
C2 = "Phallo"
min_C2 = 0
max_C2 = 255
color_C2 = "Green"
min_size_C2 = "5"
max_size_C2 = "Infinity" // can be "Infinity"
min_circularity_C2 = "0"
max_circularity_C2 = "1"

doSegmentationPOI_C2 = false;
segmentation_C2 = ""; //Choose between Weka and Threshold
doAnalysis_C2 = false;

// If threshold, fill the next line
// Remove background Choose one of the two!!!
// by using rolling ball
rolling_C2 = 200 //5
// by subtracting blurry image
by_blurring_C2 = "no"
sigma_C2 = 30

// how to perform threshold ?
threshold_C2 = "globale" //globale or local

blur_C2 = 1
watershed_C2 = "yes"

// If Weka segmentation
modelPath_C2 = "";
channelUse_C2 = ""; // Weka classifier can be trained using merge image to get like DAPI+Mef2C to be more accurate, choose another Channel (a single one), or write "none"

//If colocalization analysis, you need to choose one channel as main mask
main_mask_C2 = "no" // Write "yes" if you want to use it as the main mask. Required only for colocalization analysis (choose only one channel !!!)
//----------------------------------------------------------

//----------------------------------------------------------
C3 = "DAPI"
min_C3 = 5
max_C3 = 60
color_C3 = "Blue"
min_size_C3 = "5"
max_size_C3 = "25"
min_circularity_C3 = "0.5"
max_circularity_C3 = "1"

doSegmentationPOI_C3 = false;
segmentation_C3 = ""; //Choose between Weka and Threshold
doAnalysis_C3 = false;

// If threshold, fill the next line
// Remove background Choose one of the two!!!!
// by using rolling ball
rolling_C3 = 20 //5
// by subtracting blurry image
by_blurring_C3 = "no"
sigma_C3 = 30

// how to perform threshold ?
threshold_C3 = "globale" //globale or local

blur_C3 = 1
watershed_C3 = "yes"

// If Weka segmentation
modelPath_C3 = "";
channelUse_C3 = ""; // Weka classifier can be trained using merge image to get like DAPI+Mef2C to be more accurate, choose another Channel (a single one), or write "none"

//If colocalization analysis, you need to choose one channel as main mask
main_mask_C3 = "no" // Write "yes" if you want to use it as the main mask. Required only for colocalization analysis (choose only one channel !!!)
//----------------------------------------------------------

//----------------------------------------------------------
C4 = "DAPI"
min_C4 = 0
max_C4 = 60
color_C4 = "Blue"
min_size_C4 = "2"
max_size_C4 = "20"
min_circularity_C4 = "0.10"
max_circularity_C4 = "1"

doSegmentationPOI_C4 = false;
doAnalysis_C4 = false;

segmentation_C4 = ""; //Choose between Weka and Threshold


// If threshold, fill the next line
// Remove background Choose one of the two!!!
// by using rolling ball
rolling_C4 = 50 //5
// by subtracting blurry image
by_blurring_C4 = "yes"
sigma_C4 = 30

// how to perform threshold ?
threshold_C4 = "globale" //globale or local

blur_C4 = 1
watershed_C4 = "no"

// If Weka segmentation
modelPath_C4 = "";
channelUse_C4 = ""; // Weka classifier can be trained using merge image to get like DAPI+Mef2C to be more accurate, choose another Channel (a single one), or write "none"

//If colocalization analysis, you need to choose one channel as main mask
main_mask_C4 = "no" // Write "yes" if you want to use it as the main mask. Required only for colocalization analysis (choose only one channel !!!)
//----------------------------------------------------------

///////////// Do not touch any of the following ////////////
///////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////

// Initialization 
requires("1.54e");

// Create vector for the different values that will be used for modifying each channel
C_init = newArray(C1, C2, C3, C4);
min_init = newArray(min_C1, min_C2, min_C3, min_C4);
max_init = newArray(max_C1, max_C2, max_C3, max_C4);
rolling_init = newArray(rolling_C1, rolling_C2, rolling_C3, rolling_C4);
by_blurring_init = newArray(by_blurring_C1, by_blurring_C2, by_blurring_C3, by_blurring_C4);
sigma_init = newArray(sigma_C1, sigma_C2, sigma_C3, sigma_C4);
segmentation = newArray(segmentation_C1, segmentation_C2, segmentation_C3, segmentation_C4);
threshold_init = newArray(threshold_C1, threshold_C2, threshold_C3, threshold_C4);
blur_init = newArray(blur_C1, blur_C2, blur_C3, blur_C4);
color_init = newArray(color_C1, color_C2, color_C3, color_C4);
watershed_init = newArray(watershed_C1, watershed_C2, watershed_C3, watershed_C4);
min_size = newArray(min_size_C1, min_size_C2, min_size_C3, min_size_C4);
max_size = newArray(max_size_C1, max_size_C2, max_size_C3, max_size_C4);
min_circularity = newArray(min_circularity_C1, min_circularity_C2, min_circularity_C3, min_circularity_C4);
max_circularity = newArray(max_circularity_C1, max_circularity_C2, max_circularity_C3, max_circularity_C4);
modelPath = newArray(modelPath_C1, modelPath_C2, modelPath_C3, modelPath_C4);
channelUse = newArray(channelUse_C1, channelUse_C2, channelUse_C3, channelUse_C4);
doSegmentationPOI = newArray(doSegmentationPOI_C1, doSegmentationPOI_C2, doSegmentationPOI_C3, doSegmentationPOI_C4);
main_mask = newArray(main_mask_C1, main_mask_C2, main_mask_C3, main_mask_C4);
doAnalysis = newArray(doAnalysis_C1, doAnalysis_C2, doAnalysis_C3, doAnalysis_C4);

// Check parameter
if (colocalization == "yes" && surfaceArea == "yes") {
    exit("Choose only one type of analysis (2.1)");
}

if (colocalization == "yes") {
    var found = 0; // Flag to check if "yes" is found

    for (i = 0; i < main_mask.length; i++) {
        if (main_mask[i] == "yes") {
            found = 1;
            break; // Stop looping once a "yes" is found
        }
    }

    if (found) {} else {
        exit("No main channel found for colocalization analysis");
    }
}

// Path required
functionPath = getDirectory("imagej") + "ColArea2D" + File.separator + "function" + File.separator;
runMacro(functionPath + "setWindowsLocation.ijm");

// Indicate folder for saving
if (input == "") {
    input = getDirectory("Choose a INPUT Directory");
} else {
    input = input;
}

if (output == "") {
    outputInit = getDirectory("Choose a OUTPUT Directory");
} else {
    outputInit = output;
}

//-- Create for loop to analyse each image from a folder.
imageList = getFileList(input + File.separator);

// Open the image in batch mode
for (nbrImageAnalyzed = 0; nbrImageAnalyzed < imageList.length; nbrImageAnalyzed++) {

    // Reinitialized tables and ROI manager
    run("Clear Results");
    close("Results");
    close("Summary");
    close("Log");
    close("B&C");
    close("Threshold");
    roiManager("reset");
    close("*");
    setBatchMode(false);

    // Open Image and get information
    print("Open image " + nbrImageAnalyzed+1);
    open(input + File.separator + imageList[nbrImageAnalyzed]);

    // Ask whether the user want to analyse the image.
    Dialog.createNonBlocking("Analysis Image");
    Dialog.addMessage("Examine the image. When ready, choose an option:");
    Dialog.addChoice("Do you want to analyze the image?", newArray("yes", "no"), "yes");
    Dialog.addChoice("Do you want to modify the channel brightness?", newArray("yes", "no"), "yes");
    Dialog.addChoice("Do you want to adjust the channel setting?", newArray("yes", "no"), "no");
    Dialog.addChoice("Do you want to crop the image?", newArray("yes", "no"), "no");
    Dialog.show();
    analyzeChoice = Dialog.getChoice();
    change_brightness = Dialog.getChoice();
    adjust_brightness = Dialog.getChoice();
    need_to_crop = Dialog.getChoice();

    if (analyzeChoice == "Yes") {
        getDimensions(width, height, channels, slices, frames);
        nameImage = getTitle();

        // Macro to create folder if it does not exist
        list = getFileList(outputInit);
        if (list.length == 0) {
            output = outputInit + outputFolderName;
            File.makeDirectory(output);
            output_result = output + File.separator + "Result";
            File.makeDirectory(output_result);
            output = output + File.separator + nameImage;
            File.makeDirectory(output);
        } else {
            for (h = 0; h < list.length; h++) {
                if ((indexOf(list[h], outputFolderName) >= 0)) {
                    output = outputInit + outputFolderName;
                    output_result = output + File.separator + "Result";
                    output = output + File.separator + nameImage;
                    File.makeDirectory(output);
                    h = list.length;
                } else if (h < list.length - 1) {} else if (h == list.length - 1) {
                    output = outputInit + outputFolderName;
                    File.makeDirectory(output);
                    output_result = output + File.separator + "Result";
                    File.makeDirectory(output_result);
                    output = output + File.separator + nameImage;
                    File.makeDirectory(output);
                }
            }
        }
        
        print("output: "+ output);
		print("output_result: "+ output_result);

// Perform segmentation Zone of interest
		print("Check if Segmentation of particule of interest has to be done...");
		print("("+doSegmentationZOI+")");
		
            if (doSegmentationZOI) {
                if ((automated_Remote_Injury_Periinjury == "yes" && AutoSectionDef == "yes") || AutoWholeSectionDef == "yes") {
                    selectWindow(title);
                    run("Duplicate...", "duplicate");
                    rename("whole_mask");
                    selectWindow(title);
                };
                rename("init");
                run("Split Channels");

                // Change name channel according name of their labelling
                for (l = 0; l < channels; l++) {
                    selectWindow("C" + l + 1 + "-init");
                    rename(C_init[l] + "_init");
                };

                // Modify each channel
                /// For loop to modify each channel according value present in the vector.
                for (j = 0; j < channels; j++) {
                    selectWindow(C_init[j] + "_init");
                    run("Duplicate...", "title=" + C_init[j] + "_mod");
                    run(color_init[j]);
                    if (rolling_init[j] > 0 && segmentation[j] == "Threshold") {
                        run("Subtract Background...", "rolling=" + rolling_init[j]);
                    }
                    if (by_blurring_init[j] == "yes" && segmentation[j] == "Threshold") {
                        setBatchMode(true);
                        run("Duplicate...", "title=blur");
                        selectWindow("blur");
                        run("Subtract Background...", "rolling=" + sigma_init[j] + " create");
                        run("Gaussian Blur...", "sigma=" + sigma_init[j] * 2);
                        run("Calculator Plus", "i1=" + C_init[j] + "_mod" + " i2=blur operation=[Subtract: i2 = (i1-i2) x k1 + k2] k1=1 k2=0");
                        selectImage(C_init[j] + "_mod");
                        close();
                        selectImage("blur");
                        rename(C_init[j] + "_mod");
                        setBatchMode("show");
                        setBatchMode(false);
                    }
                    if (change_brightness == "yes" && adjust_brightness == "yes") {
                        run("Brightness/Contrast...");
                        setMinAndMax(min_init[j], max_init[j]);
                        waitForUser("Check Contrast then click on ok");
                        run("Apply LUT");
                    } else if (change_brightness == "yes" && adjust_brightness == "no") {
                        run("Brightness/Contrast...");
                        setMinAndMax(min_init[j], max_init[j]);
                        run("Apply LUT");
                    }
                    if (blur_init[j] > 0 && adjust_Blur == "yes" && segmentation[j] == "Threshold") {
                        run("Gaussian Blur...");
                        waitForUser("Check Blur then click on ok");
                    } else if (blur_init[j] > 0 && adjust_Blur == "no" && segmentation[j] == "Threshold") {
                        run("Gaussian Blur...", "sigma=" + blur_init[j]);
                    }
                    rename(C_init[j] + "_mod");
                }

                //Merge Images and mask and save it

                if (channels == 4) {
                    run("Merge Channels...", "c1=" + C1 + "_mod c2=" + C2 + "_mod c3=" + C3 + "_mod c4=" + C4 + "_mod create keep");
                } else if (channels == 3) {
                    run("Merge Channels...", "c1=" + C1 + "_mod c2=" + C2 + "_mod c3=" + C3 + "_mod create keep");
                } else if (channels == 2) {
                    run("Merge Channels...", "c1=" + C1 + "_mod c2=" + C2 + "_mod create keep");
                } else {
                    exit("There is only one channel");
                };

                rename("init");
                selectWindow("init");

                // Annotation of the image ‘init’.
                RoiManager.associateROIsWithSlices(false);
                RoiManager.restoreCentered(false);
                RoiManager.useNamesAsLabels(true); // Set the use of the name as the Labels of ROI display on the image
                
                keepAnalyzing = true;
        roundOfAnalyzing = 1;

        ///////////////////////////////
        while (keepAnalyzing) {
           if (roundOfAnalyzing != 1) {
                    close("Results");
                    close("Summary");
                    close("Log");
                    roiManager("reset");
                    close("*");
                    setBatchMode(false);

                    // Open Image and get information
                    open(input + File.separator + imageList[nbrImageAnalyzed]);

                    // Ask whether the user want to analyse the image.
                    Dialog.createNonBlocking("Analysis Image");
                    Dialog.addMessage("Examine the image. When ready, choose an option:");
                    Dialog.addChoice("Do you want to analyze the image?", newArray("yes", "no"));
                    Dialog.addChoice("Do you want to adjust the channel setting?", newArray("yes", "no"));
                    Dialog.addChoice("Do you want to crop the image?", newArray("yes", "no"), "no");
                    Dialog.show();
                    analyzeChoice = Dialog.getChoice();
                    adjust_brightness = Dialog.getChoice();
                    need_to_crop = Dialog.getChoice();

                    // Modify raw image (z stack, 8bits, crop etc...)
                    if (slices > 1) {
                        run("Z Project...", "projection=[Max Intensity]");
                    }

                    if (switch8bit == "yes") {
                        run("8-bit");
                    }

                    if (need_to_crop == "yes") {
                        setTool("rectangle");
                        waitForUser("CROP : Draw ROI then click on ok");
                        run("Crop");
                    }
                }

                if ((automated_Remote_Injury_PeriInjury_PeriRemote == "yes" && automated_Remote_Injury_Periinjury == "yes" && annotate_image_manually == " yes" && AutoWholeSectionDef == "yes") || (automated_Remote_Injury_PeriInjury_PeriRemote == "yes" && automated_Remote_Injury_Periinjury == "yes" && annotate_image_manually == "yes" && AutoWholeSectionDef == "no") || (automated_Remote_Injury_PeriInjury_PeriRemote == "yes" && automated_Remote_Injury_Periinjury == "yes" && annotate_image_manually == "no" && AutoWholeSectionDef == "yes") || (automated_Remote_Injury_PeriInjury_PeriRemote == "yes" && automated_Remote_Injury_Periinjury == "no" && annotate_image_manually == "yes" && AutoWholeSectionDef == "yes")) {
                    exit("Problem : Several types of annotation chosen (6).");
                } else if (automated_Remote_Injury_Periinjury == "no" && annotate_image_manually == "no" && AutoWholeSectionDef == "no" && automated_Remote_Injury_PeriInjury_PeriRemote == "no" && Injury_Remote == "no") {
                    exit("Problem : No annotation type chosen (6).");
                }

                if ((automated_Remote_Injury_Periinjury == "yes" && AutoSectionDef == "yes") || AutoWholeSectionDef == "yes") { // Use threshold and mask to circle section
                    selectWindow("whole_mask");
                    run("Make Composite");
                    run("Flatten");
                    run("8-bit");
                    run("Subtract Background...", "rolling=20 light create");
                    setThreshold(20, 255);
                    run("Threshold...");
                    run("Convert to Mask");
                    run("Analyze Particles...", "size=5000-Infinity show=[Overlay Masks] clear overlay add");
                    roiManager("Select", 0);

                    if (automated_Remote_Injury_Periinjury == "yes" && AutoSectionDef == "yes") {
                        roiManager("Rename", "whole");
                        selectWindow("init");
                        selectWindow("ROI Manager");
                        roiManager("Show All");
                        waitForUser("Check the section mask.\n\nThere should only be one mask with the name ‘whole’.\n\nIf this is not the case, delete the other ROIs and rename the appropriate mask ‘whole’.");

                    } else if (AutoWholeSectionDef == "yes") {
                        roiManager("Rename", name_section);
                        selectWindow("init");
                        selectWindow("ROI Manager");
                        roiManager("Show All");
                        waitForUser("Check the section mask.\n \nThere should only be one mask with the name" + name_section + ".\n \nIf this is not the case, delete the other ROIs and rename the appropriate mask" + name_section + ".");
                    };

                } else if (automated_Remote_Injury_Periinjury == "yes" && AutoWholeSectionDef == "no") {
                    if (AutoSectionDef != "yes" && AutoSectionDef != "no") {
                        exit("Problem : No choice for 'AutoSectionDef' (yes or no) (6).");
                    } else if (AutoSectionDef == "no") {
                        run("Line Width...", "line=1");
                        setTool("freehand");
                        waitForUser("Circle the entire section. Draw as close as possible.");
                        roiManager("Add");
                        roiManager("Select", 0);
                        roiManager("Rename", "whole");
                    } else {}

                    run("Line Width...", "line=1");
                    setTool("freehand");
                    waitForUser("Surround the wound.\n\nATTENTION: if the wound is on the periphery, circle more widely in the outer part of the heart.\n\n The injury zone will be defined more specifically according to the previous mask.");
                    roiManager("Add");
                    roiManager("Show None");
                    roiManager("Deselect");
                    roiManager("Select", newArray(0, 1));
                    roiManager("AND");
                    roiManager("Add");
                    roiManager("Select", 2);
                    roiManager("Rename", "injury");
                    roiManager("Select", 1);
                    roiManager("delete");
                    roiManager("Show All");
                    roiManager("Show None");
                    roiManager("Select", 1);
                    getPixelSize(unit, pixelWidth, pixelHeight);
                    scale = 1 / pixelWidth;
                    radius_circle = radius_circle * scale;
                    getSelectionCoordinates(xpoints, ypoints);
                    for (i = 0; i < lengthOf(xpoints); i++) {
                        makeOval(xpoints[i] - radius_circle, ypoints[i] - radius_circle, 2 * radius_circle, 2 * radius_circle);
                        roiManager("Add");
                    };
                    n = roiManager("count");
                    roiManager("Select", Array.slice(Array.getSequence(n), 2));
                    roiManager("Combine");
                    roiManager("Add");
                    roiManager("Select", Array.slice(Array.getSequence(n), 2));
                    roiManager("delete");
                    roiManager("Select", newArray(1, 2));
                    roiManager("Combine");
                    roiManager("Add");
                    roiManager("Select", newArray(0, 3));
                    roiManager("AND");
                    roiManager("Add");
                    roiManager("Select", 4);
                    roiManager("Select", newArray(1, 4));
                    roiManager("XOR");
                    roiManager("Add");
                    roiManager("Select", 5);
                    roiManager("Rename", "periinjury");
                    roiManager("Select", newArray(0, 1, 5));
                    roiManager("XOR");
                    roiManager("Add");
                    roiManager("Select", newArray(0, 6));
                    roiManager("AND");
                    roiManager("Add");
                    roiManager("Select", 7);
                    roiManager("Rename", "uninjured");
                    roiManager("Select", newArray(0, 2, 3, 4, 6));
                    roiManager("delete");
                    name_crop = newArray("injury", "periinjury", "uninjured");
                    selectWindow("ROI Manager");
                    roiManager("Show All with labels");
                    waitForUser("Check masks.");
                    roiManager("Show None");
                    roiManager("Deselect");
                    setBatchMode(true);

                } else if (automated_Remote_Injury_Periinjury == "no" && annotate_image_manually == "yes") {
                    if (manual_with_straight == "yes" && manula_with_cercle == "no") {
                        run("Line Width...", "line=1");
                        setTool("line");
                        waitForUser("Drawing lines to mark areas of interest.\n \n If several lines need to be drawn, draw one line, then press ‘T’, and draw the second line, etc...");
                        roiManager("Show All");
                        run("Flatten");
                        selectWindow("init");
                        run("Close");
                        selectWindow("init-1");
                        rename("init");
                        roiManager("reset");
                    } else if (manual_with_straight == "no" && manula_with_cercle == "yes") {
                        setTool("multipoint");
                        waitForUser("Click around the area of interest (e.g. the edge of the wound).");
                        getPixelSize(unit, pixelWidth, pixelHeight);
                        scale = 1 / pixelWidth;
                        radius_circle = radius_circle * scale;
                        getSelectionCoordinates(xpoints, ypoints);
                        for (i = 0; i < lengthOf(xpoints); i++) {
                            makeOval(xpoints[i] - radius_circle, ypoints[i] - radius_circle, 2 * radius_circle, 2 * radius_circle);
                            roiManager("Add");
                        };
                        roiManager("Show All");
                        run("Flatten");
                        selectWindow("init");
                        run("Close");
                        selectWindow("init-1");
                        rename("init");
                        roiManager("reset");
                    }
                }

                //Make analysis peri injury in injury side and remote side
                if (automated_Remote_Injury_PeriInjury_PeriRemote == "yes") {

                    attemptedSplitting = true;
                    while (attemptedSplitting) { // While loop to reattempt to create AOI in case where split from ROI manager do not work.

                        //-- Set up
                        roiManager("reset");
                        run("Set Measurements...", "area redirect=None decimal=2");
                        roiManager("Show All without labels");

                        Dialog.create("Type of section");
                        Dialog.addChoice("Is there an injury", newArray("yes", "no"));
                        Dialog.show();
                        sectionType = Dialog.getChoice();

                        if (sectionType == "no") {
                            run("Line Width...", "line=1");
                            setTool("freehand");
                            waitForUser("Draw whole section");
                            roiManager("Add");
                            roiManager("Select", 0);
                            roiManager("Rename", "uninjured");
                            attemptedSplitting = false;

                        } else if (sectionType == "yes") {
                            run("Line Width...", "line=1");
                            setTool("freehand");
                            waitForUser("Draw whole section");
                            roiManager("Add"); // ROI number 0
                            roiManager("Select", 0);
                            roiManager("Rename", "whole");
                            setTool("freeline");
                            waitForUser("Draw border");
                            roiManager("Add"); // ROI number 1
                            roiManager("Select", newArray(0, 1));
                            roiManager("AND");
                            roiManager("Add"); // ROI number 2
                            roiManager("deselect");
                            roiManager("Select", 2);
                            roiManager("Rename", "border");
                            roiManager("deselect");
                            roiManager("Show None");

                            getPixelSize(unit, pixelWidth, pixelHeight);
                            scale = 1 / pixelWidth;
                            radius_circle_temp = radius_circle * scale;
                            getSelectionCoordinates(xpoints, ypoints);

                            newX = newArray();
                            newY = newArray();
                            for (i = 0; i < xpoints.length; i += 5) {
                                newX = Array.concat(newX, xpoints[i]);
                                newY = Array.concat(newY, ypoints[i]);
                            }

                            for (i = 0; i < lengthOf(newX); i++) {
                                makeOval(newX[i] - radius_circle_temp, newY[i] - radius_circle_temp, 2 * radius_circle_temp, 2 * radius_circle_temp);
                                roiManager("Add");
                                roiManager("Show None");
                            };

                            n = roiManager("count");
                            arrayROIcircle = Array.getSequence(n);
                            arrayROIcircle = Array.slice(arrayROIcircle, 3, n);
                            roiManager("Select", arrayROIcircle);
                            roiManager("Combine");
                            roiManager("Add"); // ROI number 3
                            roiManager("Select", arrayROIcircle);
                            roiManager("delete");
                            roiManager("Select", 3);
                            roiManager("Rename", "periInjury");
                            roiManager("deselect");

                            roiManager("Select", newArray(0, 2, 3));
                            roiManager("XOR");
                            roiManager("Add"); // ROI number 4
                            roiManager("Select", 4);
                            roiManager("Rename", "wholeROI");
                            roiManager("deselect");
                            roiManager("Select", newArray(0, 4));
                            roiManager("AND");
                            roiManager("Add"); // ROI number 5
                            roiManager("Select", 5);
                            roiManager("Rename", "awayArea&border");
                            roiManager("Select", newArray(3, 4));
                            roiManager("XOR");
                            roiManager("Add"); // ROI number 6
                            roiManager("Select", newArray(2, 5));
                            roiManager("XOR");
                            roiManager("Add"); // ROI number 7
                            roiManager("Select", 7);
                            roiManager("Rename", "awayArea");


                            // Attempt to split ROIs
                            initialCount1 = roiManager("count");
                            run("Set Measurements...", "area display redirect=None decimal=2");
                            eval("roiManager('Split');");
                            finalCount1 = roiManager("count");
                            checkSplitting = false;

                            // Check if splitting was successful and keeping going it true
                            if (finalCount1 > initialCount1) {
                                roiManager("Select", 7);
                                roiManager("Measure");
                                splitingZoneArea = getResult("Area", 0); // Take the measure of the splitting zone
                                run("Clear Results");

                                // Measre all ROI one by one and delete those that are an Area that inf or egale at 0.2% of the splitting zone	
                                RoiToDelete = newArray();
                                n = roiManager("count");
                                for (i = roiManager("count") - 1; i > 7; i--) {
                                    roiManager("deselect");
                                    roiManager("select", i);
                                    run("Measure");
                                    roiArea = getResult("Area", nResults - 1);
                                    if (roiArea <= 0.002 * splitingZoneArea) { // Every ROI with an area inf or egal à 0.2% of the splitting ROI are deleted
                                        index = roiManager("index");
                                        RoiToDelete = Array.concat(RoiToDelete, index);
                                        print("ROI index " + index + " and has area " + roiArea + " and is marked for deletion");
                                    }
                                }

                                if (RoiToDelete.length > 0) {
                                    roiManager("deselect");
                                    roiManager("select", RoiToDelete);
                                    roiManager("delete");
                                }

                                // Check wheter the spliting create the same area than the splitting zone
                                // If yes, spliting does not work, can be explained by the fact that either Remote or Injury zone are to small
                                run("Clear Results");
                                roiManager("deselect");
                                roiManager("select", 7);
                                roiManager("measure");
                                splittedROIvalue = getResult("Area", nResults - 1);

                                roiManager("deselect");
                                roiManager("select", roiManager("count") - 1);
                                roiManager("measure");
                                lastROIvalue = getResult("Area", nResults - 1);

                                roiManager("deselect");
                                roiManager("select", roiManager("count") - 2);
                                roiManager("measure");
                                secondlastROIvalue = getResult("Area", nResults - 1);

                                delta1 = Math.abs(splittedROIvalue - lastROIvalue);
                                delta2 = Math.abs(splittedROIvalue - secondlastROIvalue);

                                if ((delta1 >= 10 || delta2 >= 10) && roiManager("count") > 9) {
                                    checkSplitting = true;

                                    // If spliting works properly, rename the ZOI according and remove all extra useless ROI.
                                    var ZOI = newArray("Injury", "Remote");

                                    for (i = roiManager("count") - 1; i > 7; i--) {
                                        roiManager("deselect");
                                        roiManager("Select", i);
                                        roiName = Roi.getName();
                                        ZOI = renameArea(ZOI);
                                    }

                                    //-- Create the two peri-injury area
                                    roiManager("Select", newArray(3, 6));
                                    roiManager("AND");
                                    roiManager("Add");
                                    roiManager("Select", 10);

                                    // Attempt to split ROIs
                                    initialCount2 = roiManager("count");
                                    eval("roiManager('Split');");
                                    finalCount2 = roiManager("count");

                                    // Check if splitting was successful
                                    if (finalCount2 > initialCount2) {
                                        n = roiManager("count");

                                        for (i = 11; i < n; i++) {
                                            roiManager("select", i);
                                            run("Enlarge...", "enlarge=1 pixel");
                                            roiManager("Add");
                                            check = 0;

                                            m = roiManager("count") - 1;

                                            for (j = 8; j < 10; j++) {
                                                roiManager("select", newArray(m, j));
                                                roiManager("AND");

                                                // If there's an overlap, the ROIs are close
                                                if (selectionType() > -1) {
                                                    roiManager("deselect");
                                                    roiManager("Select", j);
                                                    roiName = Roi.getName();
                                                    roiManager("deselect");
                                                    roiManager("select", i);
                                                    roiManager("Rename", "peri-" + roiName);
                                                    check = 1;
                                                }
                                            }
                                            if (check == 0) {
                                                roiManager("deselect");
                                                roiManager("select", i);
                                                roiManager("delete");
                                            }
                                        }

                                        roiManager("deselect");
                                        roiManager("Select", newArray(0, 1, 2, 3, 4, 5, 6, 7, 10, 13, 14));
                                        roiManager("delete");
                                        roiManager("show all without labels");
                                        selectWindow("ROI Manager");
                                        waitForUser("Check masks. Correct if necessary");
                                        roiManager("Show None");
                                        roiManager("Deselect");
                                        setBatchMode(true);
                                        attemptedSplitting = false;
                                    }
                                } else {
                                    checkSplitting = false;
                                    for (i = roiManager("count") - 1; i > 7; i--) {
                                        roiManager("select", i);
                                    };
                                    roiManager("delete");
                                };
                            };

                            ///// If Remote or Injury zone are to small, thus only three zone appear peri-Injury, peri-Remote and Injury or Remote
                            if (checkSplitting == false || finalCount1 == initialCount1) {

                                if (finalCount1 > initialCount1) { // In case that ROI index 7 "awayArea" give more than on ROI when split, keep the bigger one.

                                    roiManager("deselect");
                                    if (roiManager("count") > 8) {
                                        for (i = 8; i < roiManager("count"); i++) {
                                            roiManager("deselect");
                                            roiManager("select", i);
                                            roiManager("delete");
                                        };
                                    };

                                    roiManager("select", 7);
                                    roiManager("split");
                                    RoiToDelete = Array.concat(RoiToDelete, 7);
                                    roiManager("deselect");
                                    roiManager("select", RoiToDelete);
                                    roiManager("delete");
                                    roiManager("select", 7);
                                    roiManager("rename", "awayArea");
                                }

                                run("Set Measurements...", "area display redirect=None decimal=2");
                                roiManager("deselect");
                                roiManager("Select", newArray(6, 7));
                                roiManager("XOR");
                                roiManager("Add");
                                roiManager("deselect");
                                roiManager("select", 8);
                                roiManager("Measure");

                                splitingZoneArea = getResult("Area", 0); // Take the measure of the splitting zone
                                run("Clear Results");
                                roiManager("deselect");
                                roiManager("select", 8);
                                roiManager("Split");


                                // Extract the relevant parts from the names of the two last result that interest us
                                roiManager("deselect");
                                roiManager("select", 8);
                                roiManager("delete");

                                n = roiManager("count");
                                arrayROIcircle = Array.getSequence(n);
                                arrayROIcircle = Array.slice(arrayROIcircle, 8, n);
                                roiManager("deselect");
                                roiManager("Select", arrayROIcircle);


                                // Measure all ROI one by one and delete those that are an Area that inf or egale at 1% of the splitting zone		
                                RoiToDelete = newArray();
                                n = roiManager("count");
                                for (i = roiManager("count") - 1; i > 7; i--) {
                                    roiManager("deselect");
                                    roiManager("select", i);
                                    run("Measure");
                                    roiArea = getResult("Area", nResults - 1);
                                    if (roiArea <= 0.01 * splitingZoneArea) {
                                        index = roiManager("index");
                                        RoiToDelete = Array.concat(RoiToDelete, index);
                                        print("ROI index " + index + " and has area " + roiArea + " and is marked for deletion");
                                    }
                                }

                                if (RoiToDelete.length > 0) {
                                    roiManager("deselect");
                                    roiManager("select", RoiToDelete);
                                    roiManager("delete");
                                }


                                Table.sort("Area");
                                tableSize = Table.size;
                                n = roiManager("count");

                                // If spliting works properly, rename the ZOI according and remove all extra useless ROI.
                                var ZOI = newArray("peri-Injury", "peri-Remote");

                                for (i = roiManager("count") - 1; i > 7; i--) {
                                    roiManager("deselect");
                                    roiManager("Select", i);
                                    roiName = Roi.getName();
                                    ZOI = renameArea(ZOI);
                                }

                                // Give name to the Remote or Injury area.			
                                giveROIName = true;
                                errorCount = 0;
                                roiManager("deselect");
                                roiManager("select", 7);
                                run("Enlarge...", "enlarge=1 pixel");
                                roiManager("Add");

                                for (i = 8; i < 10; i++) {
                                    roiManager("deselect");
                                    roiManager("select", newArray(10, i));
                                    roiManager("AND");
                                    if (selectionType() > -1) {
                                        roiManager("deselect");
                                        roiManager("select", i);
                                        roiName = Roi.getName();
                                        roiName = split(roiName, "-");
                                        roiName = roiName[1];
                                        roiManager("deselect");
                                        roiManager("select", 7);
                                        roiManager("Rename", roiName);
                                        giveROIName = false;
                                    } else {
                                        errorCount++;
                                    };
                                };

                                if (errorCount < 2) {
                                    roiManager("deselect");
                                    roiManager("Select", newArray(0, 1, 2, 3, 4, 5, 6, 10));
                                    roiManager("delete");
                                    roiManager("show all without labels");
                                    selectWindow("ROI Manager");
                                    waitForUser("Check masks. Correct if necessary");
                                    roiManager("Show None");
                                    roiManager("Deselect");
                                    setBatchMode(true);
                                    attemptedSplitting = false;
                                };
                            };

                            if (attemptedSplitting == true) {
                                waitForUser("The attempt to create the different zone of interest has failed. \nPress ok and retry.");
                            }
                        }
                    }
                }

                if (Injury_Remote == "yes") {
                    //-- Set up
                    roiManager("reset");
                    run("Set Measurements...", "area redirect=None decimal=2");
                    roiManager("Show All without labels");

                    Dialog.create("Type of section");
                    Dialog.addChoice("Is there an injury", newArray("yes", "no"));
                    Dialog.show();
                    sectionType = Dialog.getChoice();

                    if (sectionType == "no") {
                        run("Line Width...", "line=1");
                        setTool("freehand");
                        waitForUser("Draw whole section");
                        roiManager("Add");
                        roiManager("Select", 0);
                        roiManager("Rename", "uninjured");
                        attemptedSplitting = false;
                        keepAnalyzing = false;

                    } else if (sectionType == "yes") {
                        run("Line Width...", "line=1");
                        setTool("freehand");
                        waitForUser("Circle the entire section. Draw as close as possible.");
                        roiManager("Add");
                        roiManager("Select", 0);
                        roiManager("Rename", "whole");
                        run("Line Width...", "line=1");
                        setTool("freehand");
                        waitForUser("Surround the wound.\n\nATTENTION: if the wound is on the periphery, circle more widely in the outer part of the heart.\n\n The injury zone will be defined more specifically according to the previous mask.");
                        roiManager("Add");
                        roiManager("Show None");
                        roiManager("Deselect");
                        roiManager("Select", newArray(0, 1));
                        roiManager("AND");
                        roiManager("Add");
                        roiManager("Select", 2);
                        roiManager("Rename", "injury");
                        roiManager("Select", 1);
                        roiManager("delete");
                        roiManager("Select", newArray(0, 1));
                        roiManager("XOR");
                        roiManager("Add");
                        roiManager("Select", 2);
                        roiManager("Rename", "remote");
                        keepAnalyzing = false;
                    }
                }
				
				print("Draw zone of interest succeed. Creation of readout image '_ZoneOfInterest'... ");
                ///-- Creating an AOI control image --///
                //-- Create an Image of the whole section showing the region of interest use for quantification
                setBatchMode(false);
                selectWindow("init");
                runMacro(functionPath + "DrawAreaOfInterest.ijm");
                selectWindow("init");
                saveAs("jpeg", output + File.separator + nameImage + "_ZoneOfInterest.jpeg");
                
                print("Save area of zone of interest...");
                selectWindow("Results");
                saveAs("results", output_result + File.separator + "AOI_area_" + nameImage + ".csv");
                print("Save area of zone of interest done!");


                //-- Save ROI of different area of interest in the output folder.
                print("Save ROI of zone of interest...");
                roiManager("deselect");
                n = roiManager("count");
                roiManager("Save", output + File.separator + "RoiSet.zip");
                roiManager("reset");
                print("Save ROI of zone of interest done!");
            }
            print("Segmentation of zone of interest done!");
            }

            ////Segmentation.
            // Segmentation base on mask
            print("Check if Segmentation of particule of interest has to be done...");
            doSegmentationPOIString = String.join(doSegmentationPOI);
            print("("+doSegmentationPOIString+")");
            
            if(doSegmentationPOIString.contains(true)) {
            	print("Start Segmentation of particule of interest");
            for (j = 0; j < channels; j++) {
                if (doSegmentationPOI[j]) {

                    if (threshold_init[j] == "globale" && segmentation[j] == "Threshold") {
                        run("Duplicate...", "title=C" + j + 1 + "_mask");
                        run("Grays");
                        run("Threshold...");
                        setAutoThreshold("IJ_IsoData dark no-reset");
                        call("ij.plugin.frame.ThresholdAdjuster.setMode", "Red");
                        setOption("BlackBackground", true);
                        waitForUser("Check Threshold then click on ok. Compare mask (red) with real image (gray)");
                        run("Convert to Mask");
                        if (watershed_init[j] == "yes") {
                            run("Watershed");
                            run("Fill Holes");
                        }
                        rename(C_init[j] + "_mask");
                        saveAs("Tiff", output + File.separator + "Mask_" + nameImage + "_" + C_init[j] + ".tif");
                    }

                    // Segmentation base on Weka
                    if (segmentation[j] == "Weka") {
                        run("Duplicate...", "title=C" + j + 1 + "_mask");
                        // STEP 1: Open TWS GUI (holds the WekaSegmentation instance)
                        run("Trainable Weka Segmentation");
                        wait(2000); // let GUI fully load

                        // STEP 2: Load model into the GUI instance
                        call("trainableSegmentation.Weka_Segmentation.loadClassifier", modelPath[j]);

                        // STEP3: get Results
                        call("trainableSegmentation.Weka_Segmentation.getResult");

                        //STEP4: Thresholding
                        setAutoThreshold("Default dark");
                        setOption("BlackBackground", true);
                        setThreshold(0, 0);
                        run("Convert to Mask");

                        if (getPixel(1, 1) == 255) {
                            setThreshold(0, 254);
                            run("Convert to Mask");
                        }
                        rename(C_init[j] + "_mask");
                        saveAs("Tiff", output + File.separator + "Mask_" + nameImage + "_" + C_init[j] + ".tif");
                    }
                }
            }
            } else {
            	print("Segmentation of particule of interest not asked...");
            }

            //-- Start analysis by finding particule/nuclei of interest --//
            //-- For each image _mask and its is related image _init
            //-- For each area of interest, 
            //-- the image_mask, image_init & image_mod will be crop according the area of interest,
            //-- roiManager will be clean to be free for getting ROI from mask
            //-- threshold will be done on image_mask to get the mask of each area
            //-- the masks will be used on the image_init,
            //-- area, Mean gray value, Integrate density and Min & Max gray value will be measured
            doAnalysisString = String.join(doAnalysis);
            print("Check if analysis has to be done...");
            print("("+doAnalysisString+")");


            if (doAnalysisString.contains(true)) {
            print("Start analysis");
                setBatchMode(true);

                // Set different features : measurements and background color
                run("Set Measurements...", "area mean standard min integrated display add redirect=None decimal=2");
                setBackgroundColor(0, 0, 0);
                setThreshold(255, 255);
                setOption("BlackBackground", true);

                // -- Create for loop according the number of area of interest
                i = 0;

                for (i = 0; i < n; i++) {
                    roiManager("Open", output + File.separator + "RoiSet.zip");
                    roiManager("select", i);
                    roiName = Roi.getName;
                    roiManager("Show All");
                    roiManager("Show None");
                    roiManager("reset");

                    //-- Create a second loop for the number of channel present in the analysis
                    for (j = 0; j < channels; j++) {
                        roiManager("Open", output + File.separator + "RoiSet.zip");

                        //--if local thresholding, thus crop image and create mask
                        if (threshold_init[j] == "local") {
                            setBatchMode(false);
                            selectImage(C_init[j] + "_mod");
                            run("Duplicate...", "title=" + C_init[j] + "_mask");
                            roiManager("Select", i);
                            run("Crop");
                            run("Clear Outside");
                            roiManager("reset");
                            run("Grays");
                            run("Threshold...");
                            setAutoThreshold("IJ_IsoData dark no-reset");
                            call("ij.plugin.frame.ThresholdAdjuster.setMode", "Red");
                            setOption("BlackBackground", true);
                            waitForUser("Check Threshold then click on ok. Compare mask (red) with real image (gray)");
                            run("Convert to Mask");
                            if (watershed_init[j] == "yes") {
                                run("Watershed");
                                run("Fill Holes");
                            }
                            rename(C_init[j] + "_mask-" + roiName);
                            setBatchMode(true);

                            //-- Crope image_mask according ROI number i
                        } else {
                            selectImage(C_init[j] + "_mask");
                            run("Duplicate...", "title=" + C_init[j] + "_mask-" + roiName);
                            roiManager("Select", i);
                            run("Crop");
                            run("Clear Outside");
                            roiManager("reset");
                        }

                        //-- Crope image_init according ROI number i
                        roiManager("Open", output + File.separator + "RoiSet.zip");
                        selectImage(C_init[j] + "_init");
                        run("Duplicate...", "title=" + C_init[j] + "_init-" + roiName);
                        roiManager("Select", i);
                        run("Crop");
                        run("Clear Outside");
                        run("Duplicate...", "title=temp");
                        saveAs("Tiff", output + File.separator + "RawImage_" + nameImage + "_" + C_init[j] + "_" + roiName + ".tif");
                        close();
                        roiManager("reset");

                        //-- Get particules for Analyze Particles.
                        selectImage(C_init[j] + "_mask-" + roiName);
                        setAutoThreshold("Default dark");
                        run("Threshold...");
                        run("Convert to Mask");

                        //-- Get ROI from individuals particules 
                        run("Set Measurements...", "add redirect=None");
                        run("Analyze Particles...", "size=" + min_size[j] + "-" + max_size[j] + " circularity=" + min_circularity[j] + "-" + max_circularity[j] + " show=[Overlay Masks] add");
                        roiCount = roiManager("count");

                        if (roiCount > 0) {
                            roiManager("Save", output + File.separator + nameImage + "_" + C_init[j] + "_" + roiName + ".zip");
                        } else {
                            print("No ROI found for" + C_init[j] + "_" + roiName);
                        }
                        //Restore roiManager
                        roiManager("reset");
                    }
                }

                conditionalClose("Results");
                conditionalClose("Summary");
                conditionalClose("Log");
                close("*");

                //-- Macro to create Image montage for each AOIs
                modChannelName = newArray("*None*", "*None*", "*None*", "*None*", "*None*", "*None*", "*None*");

                roiManager("Open", output + File.separator + "RoiSet.zip");
                n = roiManager("count");

                for (i = 0; i < n; i++) {
                    roiManager("reset");
                    roiManager("Open", output + File.separator + "RoiSet.zip");
                    roiName = RoiManager.getName(i);

                    for (j = 0; j < channels; j++) {
                        open(output + File.separator + "RawImage_" + nameImage + "_" + C_init[j] + "_" + roiName + ".tif");
                        name = getTitle();
                        modChannelName[j] = name;
                        run("8-bit");
                        run(color_init[j]);
                        run("Duplicate...", "title=grays_" + name);
                        run("Grays");
                        run("RGB Color");
                    }

                    run("Merge Channels...", "c1=" + modChannelName[0] + " c2=" + modChannelName[1] + " c3=" + modChannelName[2] + " c4=" + modChannelName[3] + " c5=" + modChannelName[4] + " c6=" + modChannelName[5] + " c7=" + modChannelName[6] + " create keep");
                    run("Flatten");
                    run("RGB Color");
                    rename(0);
                    close("Composite");

                    for (k = 0; k < channels; k++) {
                        selectImage(modChannelName[k]);
                        close();
                    }

                    //-- Set up middle of the text
                    // Get image dimensions and setup new rectangle for the top of the image containing the legend (newHeight)
                    width = getWidth();
                    height = getHeight();
                    newWidth = width + 500;
                    newHeight = height + 500;

                    // Save dimension of image. This will be used latter for the analysis (create black image and draw particule)
                    run("Clear Results"); // Optional: Clears existing results if needed
                    setResult("Width", 0, width);
                    setResult("Height", 0, height);
                    updateResults();
                    saveAs("Results", output + File.separator + nameImage + "_" + roiName + "_DIM.csv");

                    //-- Set up parameters for text / legends
                    fontSize = 60;
                    setFont("Arial", fontSize, "antialiased");
                    setJustification("center");
                    // Calculate center position in the channel legend box (middleTop)
                    xchannel = width / 2;
                    ychannel = 500 / 2;
                    // Calculate center position in the AOI legend box (middleleft)
                    xAOI = 500 / 2;
                    yAOI = (height / 2) + 500;

                    roiManager("reset");

                    // Set up line lenght
                    run("Line Width...", "line=1");

                    for (l = 0; l < channels + 1; l++) {
                        for (l = 0; l < channels; l++) {
                            roiManager("Show All without labels");
                            file = nameImage + "_" + C_init[l] + "_" + roiName;
                            openROIIfExists(file, output + File.separator);
                            //Choose color index
                            setLineWidth(3);
                            colorTemp = toLowerCase(color_init[l]);
                            if (matches(colorTemp, "grays")) {
                                colorTemp = "#FFFF00";
                            } else if (matches(colorTemp, "blue")) {
                                colorTemp = "#009ff7";
                            };
                            setColor(colorTemp);
                            Color.setForeground(colorTemp);
                            setFont("Arial", fontSize, "antialiased");
                            selectImage("grays_" + modChannelName[l]);
                            roiManager("Deselect");
                            roiManager("draw");
                            rename(l + 1);
                            //Enlarge image in height by 500px.
                            run("Canvas Size...", "width=" + width + " height=" + newHeight + " position=Bottom-Center");

                            //Create a new image that will be the channel legend
                            newImage("Legend", "RGB black", width, 500, 1);
                            text = C_init[l];
                            textWidth = getStringWidth(text);
                            textHeight = getValue("font.height");
                            textX = xchannel - (textWidth / 2);
                            textY = ychannel + (textHeight / 4);
                            drawString(text, textX, textY);

                            //Add legend top of the image
                            run("Insert...", "source=Legend destination=" + l + 1 + " x=0 y=0");
                            close("Legend");

                            // Draw ROI in the merge image
                            selectImage("0");
                            roiManager("Deselect");
                            roiManager("draw");
                            roiManager("reset");
                        };

                        // Add legend top of the merge image
                        //Enlarge image in height by 500px.
                        selectImage("0");
                        run("Canvas Size...", "width=" + newWidth + " height=" + newHeight + " position=Bottom-Center");
                        //Create a new image that will be the channel legend
                        setForegroundColor(255, 255, 255);
                        newImage("Legend", "RGB black", width, 500, 1);
                        text = "Merge";
                        textWidth = getStringWidth(text);
                        textHeight = getValue("font.height");
                        textX = xchannel - (textWidth / 2);
                        textY = ychannel + (textHeight / 4);
                        drawString(text, textX, textY);
                        //Add legend top of the image
                        run("Insert...", "source=Legend destination=0 x=0 y=0");
                        close("Legend");

                        run("Images to Stack", "use");
                        run("Reverse");
                        run("Make Montage...", "columns=" + channels + 1 + " rows=1 scale=1");

                        // Enlarge Montage Image
                        getPixelSize(unit, pixelWidth, pixelHeight, pixelDepth);
                        widthMon = getWidth();
                        heightMon = getHeight();
                        newWidthMon = widthMon + (500 * pixelWidth);
                        run("Canvas Size...", "width=" + newWidthMon + " height=" + heightMon + " position=Bottom-Center");

                        //Create a new Image that will be the AOI legend
                        setColor("white");
                        newImage("Legend", "RGB black", (500 * pixelWidth), heightMon, 1);
                        text = roiName;
                        textWidth = getStringWidth(text);
                        textHeight = getValue("font.height");
                        textX = (500 * pixelWidth / 2) + (textWidth / 4);
                        textY = (heightMon / 2) - (textHeight / 2);
                        Overlay.drawString(text, textX, textY, 90.0);
                        Overlay.show();
                        run("Flatten");
                        //Add left top of the image
                        run("Insert...", "source=Legend-1 destination=Montage x=0 y=0");
                        close("Legend");
                        selectImage("Montage");
                        saveAs("tiff", output + File.separator + nameImage + "_" + roiName + "_ROIcheck");
                    };
                    close("*");
                };

                // Check whether the analysis is good or not
                setBatchMode(false);

                list = getFileList(output);
                for (i = 0; i < list.length; i++) {
                    if (endsWith(list[i], "_ROIcheck") || endsWith(list[i], "_ROIcheck.tif")) {
                        open(output + File.separator + list[i]);
                    }
                }
                run("Tile");

                // Ask whether the analysis is good.
                setTool("hand");
                Dialog.createNonBlocking("Check quality of the analysis");
                Dialog.addChoice("Check whether the signal of interest were properly selected. \n Note that if one ROI is inside another bigger ROI, \n the smaller one will not be taken into account in the analysis. \n Choose what you want to do.", newArray("Keep going in the analysis", "I want to reanalyse the image from the beginning"));
                Dialog.show();

                choice = Dialog.getChoice();
                if (choice == "I want to reanalyse the image from the beginning") {
                    //-- Delete Image and ROI to get a clean folder for reanalysing.
                    fileListToDelete = getFileList(output);
                    for (o = 0; o < fileListToDelete.length; o++) {
                        if (startsWith(fileListToDelete[o], "RawImage_")) {
                            File.delete(output + File.separator + fileListToDelete[o]);
                        } else if (endsWith(fileListToDelete[o], ".zip")) {
                            File.delete(output + File.separator + fileListToDelete[o]);
                        };
                    };
                    roundOfAnalyzing = 2;
                    // Reset any necessary variables or states here
                    // The loop will automatically restart
                } else {
                    keepAnalyzing = false;
                    roundOfAnalyzing = 1;
                }

                //////////////////////////////////////

                // If Signal of interest well defined, thus do analyses particle on the different images.
                setBatchMode(true);
                conditionalClose("Results");
                conditionalClose("Summary");
                conditionalClose("Log");
                close("*");
                roiManager("reset");

                roiManager("Open", output + File.separator + "RoiSet.zip");
                n = roiManager("count");
                roiManager("reset");

                if (surfaceArea == "yes") {
                    for (i = 0; i < n; i++) {
                        roiManager("Open", output + File.separator + "RoiSet.zip");
                        roiName = RoiManager.getName(i);
                        roiManager("reset");

                        for (j = 0; j < channels; j++) {
                            if (File.exists(output + File.separator + nameImage + "_" + C_init[j] + "_" + roiName + ".zip")) {
                                //Reopen required images.
                                open(output + File.separator + "RawImage_" + nameImage + "_" + C_init[j] + "_" + roiName + ".tif"); // Raw image that were just crop according AOI
                                roiManager("Open", output + File.separator + nameImage + "_" + C_init[j] + "_" + roiName + ".zip");

                                // Create a new image with the same size that temp image
                                // Fill ROI on this new image in white
                                // Create mask
                                selectWindow("RawImage_" + nameImage + "_" + C_init[j] + "_" + roiName + ".tif");
                                width = getWidth();
                                height = getHeight();
                                newImage("Mask", "8-bits black", width, height, 1);
                                selectWindow("Mask");
                                roiManager("deselect");
                                roiManager("Fill");
                                setAutoThreshold("Default dark");
                                run("Threshold...");
                                run("Convert to Mask");
                                rename(nameImage + "_" + C_init[j] + "_" + roiName);

                                //Run analyze Particle on Image_Mask to get the ROI of particle of interest but measure on RawImage_ Raw image
                                run("Set Measurements...", "area mean standard min integrated limit display add redirect=" + "RawImage_" + nameImage + "_" + C_init[j] + "_" + roiName + ".tif" + " decimal=2");
                                run("Analyze Particles...", "size=0-Infinity circularity=0-1.00 show=[Overlay Masks] display summarize");

                                //Save results
                                if (isOpen("Summary")) {
                                    selectWindow("Summary");
                                    saveAs("results", output_result + "/" + "Summary_" + nameImage + "_" + C_init[j] + "_" + roiName + format);
                                    close("Summary_" + nameImage + "_" + C_init[j] + "_" + roiName + format);
                                }

                                if (isOpen("Results")) {
                                    selectWindow("Results");
                                    saveAs("results", output_result + "/" + "single_element_measure_" + nameImage + "_" + C_init[j] + "_" + roiName + format);
                                    close("single_element_measure_" + nameImage + "_" + C_init[j] + "_" + roiName + format);
                                    run("Clear Results");
                                }

                                close("RawImage_" + nameImage + "_" + C_init[j] + "_" + roiName + ".tif");
                                close(nameImage + "_" + C_init[j] + "_" + roiName);
                                close("Mask");
                                roiManager("reset");
                            } else {
                                "No ROIs found for " + C_init[j] + " " + roiName
                            };
                        };
                    };
                };

                if (colocalization == "yes") {
                    // Re define channel according the channel that will be used as main channel.
                    main_channel = channels - 1;
                    C = newArray(main_channel);

                    temp = 1;
                    for (h = 0; h < channels; h++) {
                        if (main_mask[h] == "yes") {
                            C[0] = C_init[h];
                            temp = temp - 1;
                            if (temp == -2) {
                                exit("Problem: more than one channel chosen for the main mask.");
                            };
                        } else {
                            C[h + temp] = C_init[h];
                        };
                    };
                    // Concanate C array in string to pass it to MakeReadoutColoc function
                    CString = C[0]; // Start with the first element
                    for (i = 1; i < lengthOf(C); i++) {
                        CString = CString + "," + C[i]; // Concatenate with commas
                    }

                    count = 0;
                    openROIZone();
                    count = roiManager("count");

                    for (i = 0; i < n; i++) {
                        roiManager("reset");
                        openROIZone();
                        selectWindow("ROI Manager");
                        roiName = RoiManager.getName(i);
                        runMacro(functionPath + "MakeReadoutColoc.ijm",
                        output + "," + output_result + "," + nameImage + "," + roiName + "," + coefColoc + "," + CString);
                    }
                }
            } else {
            	print("Analysis not asked...");
            }
        }
   print("Image " + nbrImageAnalyzed+1 + " done!");
}

close("*");


//-- Function

function openROIIfExists(file, roiPath) {
    roiFile = roiPath + file + ".zip";
    if (File.exists(roiFile)) {
        roiManager("Open", roiFile);
    } else {
        print("ROI file not found for " + file);
    };
};

function renameArea(ZOI) {
    index = roiManager("index");
    lengthZOI = ZOI.length;

    if (lengthZOI == 2) {
        roiManager("show all without labels");
        roiManager("select", index);
        Dialog.create("Area of interest");
        Dialog.addChoice("What is this area", ZOI);
        Dialog.show();
        nameAreaTemp = Dialog.getChoice();
        roiManager("rename", nameAreaTemp);
        roiManager("show none");
        ZOI = Array.deleteValue(ZOI, nameAreaTemp);
    } else if (lengthZOI == 1) {
        nameAreaTemp = ZOI[0];
        roiManager("select", index);
        roiManager("rename", nameAreaTemp);
    }
    return ZOI;
}

function fillArray(x, y) {
    if (y < x) {
        exit("Error fillArray: need that y >= x");
    }
    temp = newArray();
    fillcount = 0;
    for (i = x; i - 1 < y; i++) {
        temp[fillcount] = i;
        fillcount++;
    }
    return temp;
}


function conditionalClose(windows) {
    if (isOpen(windows)) {
        close(windows);
    }
}

function openROIZone() {
    count = 0;
    assay = 0;
    // Essayer d'ouvrir le zip avec au maximum 10 tentatives
    while (count == 0 && assay < 10) {
        roiManager("reset"); // au lieu de "close", plus propre
        roiManager("Open", output + File.separator + "RoiSet.zip");
        wait(200); // délai pour laisser le temps à Fiji de charger les ROI
        count = roiManager("count");
        print(count);
        assay++;
    }

    if (count == 0) {
        waitForUser("ROI file containing different zone cannot be opened automatically. Open it manually.");
    }
}