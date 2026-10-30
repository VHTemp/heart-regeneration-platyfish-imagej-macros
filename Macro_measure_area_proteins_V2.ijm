/*
 * ImageJ/Fiji macro: measurement of the stained area (area fraction) of protein markers per region
 *
 * This macro is associated with the publication:
 *   Hisler et al. "The livebearers platyfish and swordtails partially
 *   regenerate their hearts with persistent scarring".
 *
 * NOTE: This is the version of the macro that was used to generate the results
 * of the paper above. It is shared for transparency and reproducibility.
 * A cleaner and more robust version is currently in production.
 *
 * Requirements: Fiji/ImageJ 1.54e or later.
 * The macro must be run on an open multichannel image (one channel per slice).
 *
 * License: MIT (see the LICENSE file)
 * SPDX-License-Identifier: MIT
 */

/// Name used to save the processed images
nameImage="VH16_30dpci_bottombis"

/// Output folder in which the results will be saved.
// Leave empty ("") to choose the folder in a dialog window when the macro starts,
// or write the full path of the folder (e.g. "/path/to/analysis").
folder = ""

/// Answer the next question by "yes" or "no"
switch8bit="yes"
need_to_crop="no"
save_raw_image="no"
z_stack="no"
change_brightness="yes"
adjust_brightness="yes"
adjust_Blur="no"

// File format used to save the result tables
format=".csv"

/// Give a name for each region (crop) to analyse (NOTE: names must be written between quotation marks)
name_crop = newArray("VH16-III_30dpci_3a","VH16-III_30dpci_3b","VH16-III_30dpci_3c","VH16-III_30dpci_3d","VH16-III_30dpci_3e","VH16-III_30dpci_3f","VH16-III_30dpci_3g","VH16-III_30dpci_3h","VH16-III_30dpci_3i","VH16-III_30dpci_3j","VH16-III_30dpci_3k","VH16-III_30dpci_3l","VH16-III_30dpci_3m","VH16-III_30dpci_3n","VH16-III_30dpci_3o","VH16-III_30dpci_3p","VH16-III_30dpci_3q","VH16-III_30dpci_3r","VH16-III_30dpci_3s","VH16-III_30dpci_3t","VH16-III_30dpci_3u","VH16-III_30dpci_3v",
"VH16-III_30dpci_4a","VH16-III_30dpci_4b","VH16-III_30dpci_4c","VH16-III_30dpci_4d","VH16-III_30dpci_4e","VH16-III_30dpci_4f","VH16-III_30dpci_4g","VH16-III_30dpci_4h","VH16-III_30dpci_4i","VH16-III_30dpci_4j","VH16-III_30dpci_4k","VH16-III_30dpci_4l","VH16-III_30dpci_4m","VH16-III_30dpci_4n","VH16-III_30dpci_4o","VH16-III_30dpci_4p","VH16-III_30dpci_4q","VH16-III_30dpci_4r","VH16-III_30dpci_4s","VH16-III_30dpci_4t","VH16-III_30dpci_4u","VH16-III_30dpci_4v");

/// Indicate for each channel:
// - what is labelled (name of the channel),
// - approximately the min and max values for the brightness (these can be adjusted during the analysis),
// - the rolling ball radius in pixels for background subtraction (write 0 to skip this step),
// - the blur (Gaussian sigma) and whether a watershed should be applied to the mask,
// - the colour you want for this channel (Red, Green, Blue, Grays (don't forget the s), Magenta, Cyan),
// - whether the stained area of this channel should be measured ("yes" or "no").
C1="Actin"
min_C1=15
max_C1=120
rolling_C1=0
blur_C1=3
watershed_C1="yes"
color_C1="Green"
measure_area_C1="yes"

C2="Fibro"
min_C2=15
max_C2=50
rolling_C2=0
blur_C2=3
watershed_C2="yes"
color_C2="Red"
measure_area_C2="yes"

C3="DAPI"
min_C3=0
max_C3=60
rolling_C3=0
blur_C3=0
watershed_C3="no"
color_C3="Blue"
measure_area_C3="no"

C4="DAPI"
min_C4=0
max_C4=60
rolling_C4=0
blur_C4=0
watershed_C4="no"
color_C4="Blue"
measure_area_C4="no"

///////////// Do not modify anything below this line ////////////
///////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////

// Initialization 
requires("1.54e");
run("Clear Results");
close("Results");
close("Summary");
close("Log");
roiManager("reset");
close("ROI Manager");

// Select the folder in which the results will be saved (if not already given above)
if (folder=="") {
	folder = getDirectory("Choose a Directory");
} else {};

list = getFileList(folder);
	// Create the 2_density_of_fibrotic_tissue folder (and its sub-folders) if it does not already exist
for (h = 0; h < list.length; h++) {
	if ((indexOf(list[h], "2_density_of_fibrotic_tissue") >= 0)) { 
		output = folder+"/2_density_of_fibrotic_tissue";
		output_result = output+ "/Result";
		output = output + File.separator + nameImage;
		File.makeDirectory(output);
		h = list.length;
	} else if (h < list.length-1 ) {}
	else if (h == list.length-1 ) {
		output = folder + File.separator + "2_density_of_fibrotic_tissue";
		File.makeDirectory(output);
		output_result = output + File.separator + "Result";
		File.makeDirectory(output_result);
		output = output + File.separator + nameImage;
		File.makeDirectory(output);
	}
}

// Create vectors containing the values used to process each channel
nbr_of_channel = nSlices;
if (nbr_of_channel<2) {
exit("Problem : Only one channel detected");
} else {};

C=newArray(C1, C2, C3, C4);
min=newArray(min_C1, min_C2, min_C3, min_C4);
max=newArray(max_C1, max_C2, max_C3, max_C4);
rolling=newArray(rolling_C1, rolling_C2, rolling_C3, rolling_C4);
blur=newArray(blur_C1, blur_C2, blur_C3, blur_C4);
color=newArray(color_C1, color_C2, color_C3, color_C4);
watershed=newArray(watershed_C1, watershed_C2, watershed_C3, watershed_C4);
measure_area=newArray(measure_area_C1, measure_area_C2, measure_area_C3, measure_area_C4);

// Modify the raw image (Z-projection, 8-bit conversion, crop, etc.)
title = getTitle();

if (switch8bit=="yes") {
	run("8-bit");
} else (switch8bit=="no") {};

if (z_stack=="yes") {
            run("Z Project...", "projection=[Max Intensity]");
			} else (z_stack=="no") {};

if (need_to_crop=="yes") {
            setTool("rectangle");
            waitForUser("CROP : Draw ROI then click on ok");
            run("Crop");
			} else (need_to_crop=="no") {};
rename("init");
run("Split Channels");

// Rename each channel according to its label
for(l=0; l<nbr_of_channel; l++) {
	selectWindow("C"+l+1+"-init");
	rename(C[l]+"-init");
};

// Modify each channel
	/// Loop to modify each channel according to the values stored in the vectors.
	/// A mask is created only if the area of this staining has to be measured.
for (j=0; j<nbr_of_channel; j++){
selectWindow(C[j]+"-init");
run(color[j]);
			if (rolling[j]>0) {
            run("Subtract Background...","rolling="+rolling[j]);
			} else (rolling[j]==0) {};
			if (change_brightness=="yes" && adjust_brightness=="yes") {
            run("Brightness/Contrast...");
            setMinAndMax(min[j], max[j]);
            waitForUser("Check Contrast then click on ok");
            run("Apply LUT");
			} else if (change_brightness=="yes" && adjust_brightness=="no") {
			run("Brightness/Contrast...");
            setMinAndMax(min[j], max[j]);
            run("Apply LUT");
			} else (change_brightness=="no") {};
			if (blur[j]>0 && adjust_Blur=="yes") {
				run("Gaussian Blur...");
				waitForUser("Check Blur then click on ok");				
			} else if (blur[j]>0 && adjust_Blur=="no") {
				run("Gaussian Blur...", "sigma="+blur[j]);
			} else (blur[j]==0) {};
			
	if(measure_area[j]=="yes") {
		run("Duplicate...", "title=C"+j+1+"_mask");
		run("Grays");
		run("Threshold...");
		setAutoThreshold("IJ_IsoData dark no-reset");
		call("ij.plugin.frame.ThresholdAdjuster.setMode", "Red");
		setOption("BlackBackground", true);
		waitForUser("Check Threshold then click on ok. Compare mask (red) with real image (gray)");
		run("Convert to Mask");
		if (rolling[j]>0) {
    	        run("Watershed");
				run("Fill Holes");
		}
		else (rolling[j]==0) {};
		if (watershed[j]=="yes") {
					run("Watershed");
					run("Fill Holes");
				} else {};
		rename(C[j]+"_mask");
		saveAs("jpeg", output+"/"+nameImage+"_"+C[j]+".jpeg");
	} else (measure_area[j]=="no") {};
};
	
// Merge the channels and save the image

if (nbr_of_channel==4){
	run("Merge Channels...", "c1="+C1+"-init c2="+C2+"-init c3="+C3+"-init c4="+C4+"-init create keep");
} else if (nbr_of_channel==3) {
	run("Merge Channels...", "c1="+C1+"-init c2="+C2+"-init c3="+C3+"-init create keep");
} else if (nbr_of_channel==2) {
	run("Merge Channels...", "c1="+C1+"-init c2="+C2+"-init create keep");
} else {
	exit("There is only one channel");
};

run("Flatten");
rename("init");
run("Duplicate...", "title="+nameImage);
saveAs("jpeg", output+"/"+nameImage+".jpeg");

// Loop to measure the stained area in each region
x=0; // index of the current ROI in the ROI Manager

for (m=0; m<name_crop.length; m++){
	// Name of the region currently analysed
	filename=name_crop[m];
	
	// Select area of interest
	selectWindow("init");
	makeOval(0, 0, 0, 0);
	setTool("freehand");
	waitForUser("Surrounding "+filename +" area , if present, then click ok. If not present, press directly on ok.");
	type = selectionType();
	if (type>-1) {
	roiManager("Add");
	roiManager("Select", x);
	roiManager("Rename", filename);
	run("Duplicate...", "title=Merge_"+filename);
	run("Clear Outside");
	selectWindow("init");
	run("Clear", "slice");
	
	for(c=0; c<nbr_of_channel; c++){
		if(measure_area[c]=="yes") {
	selectWindow(C[c]+"_mask");
	roiManager("Select", x);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[c]);
	run("Clear Outside");
	run("Set Measurements...", "display area area_fraction redirect=None decimal=2");
	run("Measure");
		} else (measure_area[c]=="no") {};
	};
	x=x+1;
	} else {};
};

if(nResults != 0) {
	selectWindow("Results");
	saveAs("results", output_result+"/"+"area_results_"+nameImage+format);
	} else {};

if(roiManager("count") != 0) {
	roiManager("Save", output+"/RoiSet.zip");
	} else {};

roiManager("reset")
close("Results");
close("Log");
close("counting_results_"+nameImage+format);

   macro "Close All Windows" { 
      while (nImages>0) { 
          selectImage(nImages); 
          close(); 
      } 
  }
