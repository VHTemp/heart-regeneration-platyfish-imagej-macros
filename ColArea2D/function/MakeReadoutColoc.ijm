/*
 * ImageJ/Fiji macro (ColArea2D, helper): colocalization readout for one zone.
 *
 * This macro is part of the code shared with the publication:
 *   Hisler et al. "The livebearers platyfish and swordtails partially
 *   regenerate their hearts with persistent scarring".
 * It is shared as is, for transparency and reproducibility.
 *
 * Argument (comma-separated, passed by runMacro):
 *   output, output_result, nameImage, roiName, coefColoc, channel 1, channel 2, ...
 *   The first channel is the main channel (main mask).
 *
 * What it does, in the zone roiName:
 *   1. For each channel, rebuilds a binary mask from the particle ROIs saved by
 *      the main macro (<image>_<channel>_<zone>.zip) and counts the particles
 *      (Result/NbrOf_table<image>_<zone>.csv).
 *   2. For each particle of the main channel, measures the mean of the mask of
 *      every other channel; the particle is counted as positive for that
 *      channel (1) when the mean is >= coefColoc % of 255, i.e. when at least
 *      coefColoc % of its area overlaps, otherwise 0
 *      (Result/single_element_measure_<image>_<main>_coloc_<channel>.csv).
 *   3. Adds one column per combination of two or more channels (1 when the
 *      particle is positive for all of them) and saves the table
 *      (Result/colocalization_<image>_<zone>.csv).
 *   4. For each channel and combination, saves a composite image with the
 *      positive particles outlined in red and the channel and zone names as
 *      legends (colocIm_<image>_<channels>_<zone>.tif).
 *
 * Called by: Macro_protein_area_analysis_final_v10.ijm (colocalization = "yes").
 * Location: Fiji.app/ColArea2D/function/MakeReadoutColoc.ijm
 *
 * License: MIT (see the LICENSE file)
 * SPDX-License-Identifier: MIT
 */

setBatchMode(true);
conditionalClose("Results");
conditionalClose("Summary");
//conditionalClose("Log");
conditionalClose(".csv");
close("*");
roiManager("reset");
roiManager("show none");

args = getArgument();
splitArgs = split(args, ",");

output = splitArgs[0];
output_result = splitArgs[1];
nameImage = splitArgs[2];
roiName = splitArgs[3];
coefColoc = parseFloat(splitArgs[4]);
C=newArray(splitArgs.length-5);
index=0;
for (i = 5; i < splitArgs.length; i++) {
	C[index] = splitArgs[i];
	index++;
}

print("Colocalization analysis for "+ nameImage +" in "+ roiName);

Table.create("NbrOf_table");
for (j = 0; j < C.length; j++) {		
		open(output + File.separator + "RawImage_" + nameImage + "_" + C[j] + "_" + roiName + ".tif"); // Raw image that were just crop according AOI
		roiManager("reset");
		//selectWindow("ROI Manager");
		//waitForUser("Check ROI Manager : does ROI manager reset");
		file = nameImage+"_"+C[j]+"_"+roiName;
		openROIIfExists(file, output+ File.separator);
		wait(120);
		detect = roiManager("count");
		selectWindow("NbrOf_table");
		Table.set(C[j], 0, detect);
		Table.update();
		
		if (j==0) {
			NbrOf_mainChannel = detect;
		}
		
		//selectWindow("ROI Manager");
		//waitForUser("Check ROI Manager : is the good file that were open ?");
		//print(detect);
		//waitForUser("Check ROI Manager : how many ROI were detected (see log) ? Does it correspond to the real number of nuclei that were detected?");
		
		// Create a new image with the same size that temp image
		// Fill ROI on this new image in white if there are ROI
		// Create mask
		selectWindow("RawImage_" + nameImage + "_" + C[j] + "_" + roiName + ".tif");
		width = getWidth();
		height = getHeight();
		print(width);
		print(height);
		//waitForUser("Check Image Mask : write done the width and height of the image. Does is correspond to the width and height that were get ?(see log)");
		close("RawImage_" + nameImage + "_" + C[j] + "_" + roiName + ".tif");
		newImage("Mask", "8-bits black", width, height, 1);
		selectWindow("Mask");
		setForegroundColor(255, 255, 255);
		setBackgroundColor(255, 255, 255);
		selectImage("Mask");
		//waitForUser("check image Mask : is their the good size ? Is it black background and white roi ?");
		
		if (detect !=0) {		
		roiManager("deselect");
		roiManager("Fill");
		wait(30);
		setAutoThreshold("Default dark");
		run("Threshold...");
		//waitForUser("Check Threshold : is only drawn ROI are selected by the auto-threshold ?");
		run("Convert to Mask");
		} else {
		setThreshold(255, 255);
		run("Threshold...");
		run("Convert to Mask");
		}
		rename(C[j]);
		selectImage(C[j]);
		print(output + File.separator + "RawImage_" + nameImage + "_" + C[j] + "_" + roiName + ".tif");
		print(output + File.separator + file);
		print(C[j]);
		//waitForUser("Check Image : Is the ROI that were drawn correspond to those that were chosen in the previous step? Does the image were properly named ?");
}

selectWindow("NbrOf_table");
Table.update();
saveAs("results", output_result+"/"+"NbrOf_table"+nameImage+"_"+roiName+".csv");
close("NbrOf_table");

if (NbrOf_mainChannel == 0){
	exit("No signal for main the main channel: " + C[0]);
}

		
for (k = 0; k < C.length; k++) {
	selectWindow(C[0]);
	//waitForUser("Check Image : Is DAPI channel ?");
	conditionalClose("Results");
	//waitForUser("Check Result : is Results closed?");
	if (k==0) {
		// Create a new filtered table
		if (isOpen("ROI Manager")) {
			roiManager("reset");
			wait(30);
		}
		run("Set Measurements...", "area mean standard min integrated limit add redirect=None decimal=2");
		run("Analyze Particles...", "size=0-Infinity circularity=0-1.00 show=Nothing display summarize add");
		wait(30);
		
		//waitForUser("Check analyze particles : is only drawn ROI are selected ?");
		roiManager("Save", output+"/mainMask"+".zip");
		m = nResults;
		particuleCount = fillArray(1,m);
		Table.create("colocalization");
		Table.setColumn("particule", particuleCount);
		//waitForUser("Check colocalization table : is their the good number of particle ?");
	} else {
		conditionalClose("Results");
		run("Set Measurements...", "area mean standard min integrated limit add redirect="+C[k]+" decimal=2");
		roiManager("deselect");
		run("Analyze Particles...", "size=0-Infinity circularity=0-1.00 show=Nothing display summarize");
		wait(30);
		print(C[k]);
		//waitForUser("Check analyze particles : is only drawn ROI are selected ? Labeled particules should be those present in the " + C[0] + "image... How many drawn particule/ROI present in " + C[k] + " are labelled by ROI from "+C[0]+" ?");
			if (isOpen("Results")) {
				for (l = 0; l < m; l++) {
    				meanValue = getResult("Mean", l);
    		
    				if (meanValue >= (coefColoc/100) * 255) { // Keep only rows that present a certain perc of overvalp
    					selectWindow("colocalization");
    					Table.set(C[k], l, "1");
    				} else {
    					selectWindow("colocalization");
						Table.set(C[k], l, "0");
					}
				}
			} else {
				for (l = 0; l < m; l++) {
				selectWindow("colocalization");
    			Table.set(C[k], l, "0");
				}
			}
	}
	
	
		// Update the table with the filtered results
		selectWindow("colocalization");
		Table.update();
				
		//waitForUser("Check colocalization table : is their the good number of particle ? Those with 1 has the nuclei that have" + C[k] + " signal ?" );
		
		selectWindow("Results");
		saveAs("results", output_result+"/"+"single_element_measure_"+nameImage+"_"+C[0]+"_coloc_"+C[k]+".csv");
		run("Clear Results");
}

selectWindow("colocalization");
Table.update();
//waitForUser("Check colocalization table : Does double colocalisation work ?" );

// 3. Create combination columns
targetChannels = Array.slice(C, 1);
combinations = getCombinations(targetChannels);

// 4. Include new combination in colocalization table 
selectWindow("colocalization");
nRows = Table.size();
for (newcombi = 0; newcombi < combinations.length; newcombi++) {
	Table.setColumn(combinations[newcombi], newArray(nRows));
}

// 4. Populate combination values
for (r = 0; r < nRows; r++) {
	for (c = 0; c < combinations.length; c++) {
		combi=split(combinations[c], "_");
		found = 1;
		
		for (check = 0; check < combi.length; check++) {
			selectWindow("colocalization");
			val=Table.getString(combi[check], r);
			if (val == 0) {
				found = 0;
				break;
			}
		}
		
		selectWindow("colocalization");
		Table.set(combinations[c], r, found);
	}
}

selectWindow("colocalization");
Table.update();
saveAs("results", output_result+"/"+"colocalization_"+nameImage+"_"+roiName+".csv");
selectWindow("colocalization_"+nameImage+"_"+roiName+".csv");
nRows = Table.size();
run("Clear Results");

all = Array.concat(C, combinations);
//Table.create("Sum_colocalization");

//for (k = 0; k < all.length; k++) {
//	if (k == 0) {
//		selectWindow("Sum_colocalization");
//		Table.set(all[k], 0, nRows);
//	} else {
//	sum = 0;
//	for (r = 0; r < nRows; r++) {
//		selectWindow("colocalization_"+nameImage+"_"+roiName+".csv");
//		value = Table.getString(all[k], r);
//		sum = sum + value;
//	}
//	selectWindow("Sum_colocalization");
//	Table.set(all[k], 0, sum);
//	Table.update();
//}
//}

//selectWindow("Sum_colocalization");
//Table.update();
//saveAs("results", output_result+"/"+"sum_colocalization_"+nameImage+"_"+roiName+".csv");

all=Array.slice(all,1);

// Create composite image of corresponding colocalization with labelled colocalization ROI 
close("*");
j=0;
for (j = 0; j < C.length; j++) {
		//Reopen required images.
		open(output + File.separator + "RawImage_" + nameImage + "_" + C[j] + "_" + roiName + ".tif"); // Raw image that were just crop according AOI
		rename(C[j]);
		
}

for (colImId = 0; colImId < all.length; colImId++) {
	// Create merge image
		//Get the name of the image to colocalize with main channel
	ColIm = all[colImId];
	nameColArr = newArray(C[0], ColIm);
	nameColIm = String.join(nameColArr, "_");
	colArr=newArray(C[0],"*None*","*None*","*None*","*None*","*None*","*None*");
	colStr = split(ColIm, "_");
	for (nStr = 0; nStr < colStr.length; nStr++) {
		colArr[nStr+1] = colStr[nStr];
	}
	
	for (im = 0; im < colArr.length; im++) {
		if (colArr[im]!="*None*") {
		selectImage(colArr[im]);
		run("Grays");
		}
	}
	run("Merge Channels...", "c1=" + colArr[0] + " c2=" + colArr[1] + " c3=" + colArr[2] + " c4=" + colArr[3] + " c5=" + colArr[4] + " c6=" + colArr[5] + " c7=" + colArr[6] + " create keep");
	run("Stack to Hyperstack...", "order=xyczt(default) channel="+colStr.length+"slice=1 frames=1 display=Grayscale");
	run("RGB Color");
	rename(nameColIm);
	
	// Remove ROI that do not show colocalization
	RoiManager.associateROIsWithSlices(false);
	RoiManager.restoreCentered(false);
	RoiManager.useNamesAsLabels(false);
	roiManager("reset");
	roiManager("Open", output+"/mainMask"+".zip");
	wait(60);
	IndArr = newArray(); // Array to note ROI that should be removed
	selectWindow("colocalization_"+nameImage+"_"+roiName+".csv");
	
	index = 0; // index variable is to increase the length of IndArr overtime
	for (IndCol = 0; IndCol < nRows; IndCol++) {
		value = Table.getString(ColIm, IndCol);
		if (value == 0) {
			IndArr[index] = IndCol;
			index++;
		}
	}
		roiManager("Select", IndArr);
		roiManager("delete");
	
	// Set up
		selectImage(nameColIm);
		getPixelSize(unit, pixelWidth, pixelHeight, pixelDepth);
		getDimensions(width, height, channels, slices, frames);
		newWidth = width + (500*pixelWidth);
		newHeight = height + (500*pixelHeight);
		
		//-- Set up parameters for text / legends
		fontSize = 60;
		setFont("Arial", fontSize, "antialiased");
		setJustification("center");

		//Create a new image that will be the channel legend
		newImage("Legend_channel", "RGB Black", width, 500*pixelHeight, slices);
		newImage("Legend_ROI", "RGB Black", height+500*pixelHeight, 500*pixelWidth, slices);
		
		// Draw on each Slice chosen ROI and name channel
		nSlice = nSlices();
		for (slice = 0; slice < nSlice; slice++) {
			selectImage("Legend_channel");
			Stack.setSlice(slice+1);
			text = colArr[slice];
			textWidth = getStringWidth(text);
			textHeight = getValue("font.height");
			textX = (width/2) - (textWidth / 2);
			textY = (500*pixelHeight/2) + (textHeight / 4);
			setForegroundColor(255, 255, 255);
			drawString(text, textX, textY);
			
			selectImage("Legend_ROI");
			Stack.setSlice(slice+1);
			text = roiName;
			textWidth = getStringWidth(text);
			textHeight = getValue("font.height");
			textX = (height/2) - (textHeight / 2);
			textY = (500*pixelWidth/2) + (textWidth / 4);
			setForegroundColor(255, 255, 255);
			drawString(text, textX, textY);
			
			selectImage(nameColIm);
			// Set up line lenght
			run("Line Width...", "line=1");
			setForegroundColor(255, 0, 0);
			setBackgroundColor(255, 255, 255);
			setSlice(slice+1);
			roiManager("Deselect");
			roiManager("draw");
			}
			
		//Add legend top of the image
		selectImage(nameColIm);
		run("Canvas Size...", "width=" + width + " height=" + newHeight + " position=Bottom-Center");
		run("Insert...", "source=Legend_channel destination="+nameColIm+" x=0 y=0");
		close("Legend_channel");
		
		//Add legend Left of the image
		run("Canvas Size...", "width=" + newWidth + " height=" + newHeight + " position=Center-Right");
		selectImage("Legend_ROI");
		run("Rotate 90 Degrees Left");
		run("Insert...", "source=Legend_ROI destination="+nameColIm+" x=0 y=0");
		close("Legend_ROI");
		
		selectImage(nameColIm);
		saveAs("tiff", output + File.separator + "colocIm_" + nameImage+"_"+nameColIm+"_"+roiName);
		
		close("Composite");
		close("colocIm_" + nameImage+"_"+nameColIm+"_"+roiName+".tif");
}
close("*.csv");
conditionalClose("Summary");
conditionalClose("Results");
conditionalClose("Log");
close("*");
		
function fillArray (x,y) {
	if (y < x) {
		exit("Error fillArray: need that y >= x");
	}
	temp = newArray();
	fillcount = 0;
	for (i = x; i-1 < y; i++) {
		temp[fillcount] = i;
		fillcount++;
	}
	return temp;
}

// Fonction pour générer les combinaisons uniques
function getCombinations(arr) {
    n = lengthOf(arr);
    result = newArray();
    
    // Parcours toutes les combinaisons possibles
    for (i = 1; i < (1 << n); i++) {
        combo = newArray();
        for (j = 0; j < n; j++) {
            if ((i & (1 << j)) != 0) {
                combo = Array.concat(combo, arr[j]);
            }
        }
        if (lengthOf(combo) > 1) { // Exclure les singletons
            result = Array.concat(result, String.join(combo, "_"));
        }
    }
    return result;
}

function conditionalClose (windows) {
	if (isOpen(windows)) {
    close(windows);
}
	}
	
	function openROIIfExists(file, roiPath) {
    roiFile = roiPath + file +".zip";
    if (File.exists(roiFile)) {
        roiManager("Open", roiFile);
    } else {
        print("ROI file not found for " + file);
    };
};