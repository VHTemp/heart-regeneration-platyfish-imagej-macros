/*
 * ImageJ/Fiji macro: colocalization analysis of up to four fluorescence channels (masks, particle counting per region)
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
nameImage="240321_uninj_muscle_1g"

/// Answer the next question by "yes" or "no"
switch8bit="no"
need_to_crop="no"
save_raw_image="yes"
z_stack="no"
change_brightness="yes"
adjust_brightness="no"
adjust_Blur="no"

// Parameters for the particle analysis (minimal size and circularity)
min_size=30
min_circularity=0.40

// File format used to save the result tables
format=".csv"

/// Give a name for each region (crop) to analyse (NOTE: names must be written between quotation marks)
name_crop = newArray("left","right");

//name_crop = newArray("injury","periinjury","uninjured");
//name_crop = newArray("uninjured");

/// Indicate for each channel:
// - what is labelled (name of the channel),
// - approximately the min and max values for the brightness (these can be adjusted during the analysis),
// - the rolling ball radius in pixels for background subtraction (useful to clean up the image and keep the nuclear signal, thus use 4 or 5; write 0 to skip this step),
// - the blur (Gaussian sigma) and whether a watershed should be applied to the mask,
// - the colour you want for this channel (Red, Green, Blue, Grays (don't forget the s), Magenta, Cyan).
C1="Tnnt"
min_C1=0
max_C1=250
rolling_C1=12
blur_C1=5
watershed_C1="yes"
color_C1="Grays"
main_mask_C1="no" // Write "yes" if you want to use it as the main mask.

C2="Tnnt2"
min_C2=0
max_C2=250
rolling_C2=40
blur_C2=5
watershed_C2="yes"
color_C2="Grays"
main_mask_C2="yes" // Write "yes" if you want to use it as the main mask.

C3="DAPI.Phalo"
min_C3=0
max_C3=250
rolling_C3=0
blur_C3=0
watershed_C3="no"
color_C3="Blue"
main_mask_C3="no" // Write "yes" if you want to use it as the main mask.

C4="DAPI"
min_C4=10
max_C4=140
rolling_C4=5
blur_C4=0
watershed_C4="no"
color_C4="Blue"
main_mask_C4="no" // Write "yes" if you want to use it as the main mask.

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
run("Set Measurements...", "limit display add redirect=None decimal=0");

// Select the folder in which the results will be saved
folder = getDirectory("Choose a Directory");
list = getFileList(folder);
	// Create the 2_colocalization_analysis folder (and its sub-folders) if it does not already exist
for (h = 0; h < list.length; h++) {
	if ((indexOf(list[h], "2_colocalization_analysis") >= 0)) { 
		output = folder+"/2_colocalization_analysis";
		output = output + File.separator + nameImage;
		File.makeDirectory(output);
		output_result = output+ "/Result";
		File.makeDirectory(output_result);
		output = output + File.separator + "Image";
		File.makeDirectory(output);
		h = list.length;
	} else if (h < list.length-1 ) {}
	else if (h == list.length-1 ) {
		output = folder + File.separator + "2_colocalization_analysis";
		File.makeDirectory(output);
		output = output + File.separator + nameImage;
		File.makeDirectory(output);
		output_result = output + File.separator + "Result";
		File.makeDirectory(output_result);
		output = output + File.separator + "Image";
		File.makeDirectory(output);
	}
}

// Create vectors containing the values used to process each channel
nbr_of_channel = nSlices;
if (nbr_of_channel<2) {
exit("Problem : Only one channel detected");
} else {};
main_channel=nbr_of_channel-1;

C_init=newArray(C1, C2, C3, C4);
min_init=newArray(min_C1, min_C2, min_C3, min_C4);
max_init=newArray(max_C1, max_C2, max_C3, max_C4);
rolling_init=newArray(rolling_C1, rolling_C2, rolling_C3, rolling_C4);
blur_init=newArray(blur_C1, blur_C2, blur_C3, blur_C4);
color_init=newArray(color_C1, color_C2, color_C3, color_C4);
watershed_init=newArray(watershed_C1, watershed_C2, watershed_C3, watershed_C4);
main_mask=newArray(main_mask_C1, main_mask_C2, main_mask_C3, main_mask_C4);
C=newArray(main_channel);
min=newArray(main_channel);
max=newArray(main_channel);
rolling=newArray(main_channel);
blur=newArray(main_channel);
color=newArray(main_channel);
watershed=newArray(main_channel);

// Reorder the channels so that the channel used as main mask is placed last.
temp=0;
for (i=0; i<nbr_of_channel; i++){
	if (main_mask[i]=="yes") {
		C[main_channel]=C_init[i];
		min[main_channel]=min_init[i];
		max[main_channel]=max_init[i];
		rolling[main_channel]=rolling_init[i];
		blur[main_channel]=blur_init[i];
		color[main_channel]=color_init[i];
		watershed[main_channel]=watershed_init[i];
		temp=temp-1;
		if (temp==-2) {
			exit("Problem: more than one channel chosen for the main mask.");
		} else {};		
	} else {
		C[i+temp]=C_init[i];
		min[i+temp]=min_init[i];
		max[i+temp]=max_init[i];
		rolling[i+temp]=rolling_init[i];
		blur[i+temp]=blur_init[i];
		color[i+temp]=color_init[i];
		watershed[i+temp]=watershed_init[i];
	};
	};
	
if (temp==0) {
	exit("Problem: No channel has been chosen for the main mask.");
	} else {};

print(nbr_of_channel + " channel detected."+ C_init[0] + " " + C_init[1] + " " + C_init[2] + " " + C_init[3]);
print("Channel " + C[main_channel] + " will be used as the main mask for colocalization analysis");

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
	rename(C_init[l]+"-init");
};

// Modify each channel
	/// Loop to modify each channel according to the values stored in the vectors.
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

			
			// Threshold, make mask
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
};
	
// Merge the channels and save the image

if (nbr_of_channel==4){
	run("Merge Channels...", "c1="+C1+"-init c2="+C2+"-init c3="+C3+"-init c4="+C4+"-init keep");
} else if (nbr_of_channel==3) {
	run("Merge Channels...", "c1="+C1+"-init c2="+C2+"-init c3="+C3+"-init keep");
} else if (nbr_of_channel==2) {
	run("Merge Channels...", "c1="+C1+"-init c2="+C2+"-init keep");
} else {
	exit("There is only one channel");
};

rename("init");
run("Duplicate...", "title="+nameImage);
saveAs("jpeg", output+"/"+nameImage+".jpeg");


//////////////////////// Colocalization analysis with 4 channels///////////////////////////////////
if (nbr_of_channel ==4) {
// Colocalization: main channel & channel 3
imageCalculator("AND create 32-bit", C[main_channel]+"_mask",C[2]+"_mask");
selectImage("Result of "+C[main_channel]+"_mask");
rename(C[main_channel]+"_"+C3+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[2]+".jpeg");

// Colocalization: main channel & channel 2
imageCalculator("AND create 32-bit", C[main_channel]+"_mask",C[1]+"_mask");
selectImage("Result of "+C[main_channel]+"_mask");
rename(C[main_channel]+"_"+C[1]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[1]+".jpeg");

// Colocalization: main channel & channel 1
imageCalculator("AND create 32-bit", C[main_channel]+"_mask",C[0]+"_mask");
selectImage("Result of "+C[main_channel]+"_mask");
rename(C[main_channel]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[0]+".jpeg");

// Colocalization: main channel & channels 2 & 1
imageCalculator("AND create 32-bit", C[main_channel]+"_"+C[0]+"_mask",C[main_channel]+"_"+C[1]+"_mask");
selectImage("Result of "+C[main_channel]+"_"+C[0]+"_mask");
rename(C[main_channel]+"_"+C[1]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[1]+"_"+C[0]+".jpeg");

// Colocalization: main channel & channels 3 & 1
imageCalculator("AND create 32-bit", C[main_channel]+"_"+C[0]+"_mask",C[main_channel]+"_"+C[2]+"_mask");
selectImage("Result of "+C[main_channel]+"_"+C[0]+"_mask");
rename(C[main_channel]+"_"+C[2]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[2]+"_"+C[0]+".jpeg");

// Colocalization: main channel & channels 3 & 2
imageCalculator("AND create 32-bit", C[main_channel]+"_"+C[1]+"_mask",C[main_channel]+"_"+C[2]+"_mask");
selectImage("Result of "+C[main_channel]+"_"+C[1]+"_mask");
rename(C[main_channel]+"_"+C[2]+"_"+C[1]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[2]+"_"+C[1]+".jpeg");

// Colocalization: main channel & channels 3 & 2 & 1
imageCalculator("AND create 32-bit", C[main_channel]+"_"+C[2]+"_"+C[1]+"_mask",C[main_channel]+"_"+C[1]+"_"+C[0]+"_mask");
selectImage("Result of "+C[main_channel]+"_"+C[2]+"_"+C[1]+"_mask");
rename(C[main_channel]+"_"+C[2]+"_"+C[1]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[2]+"_"+C[1]+"_"+C[0]+".jpeg");

// For loop for colocalization analysis
for (m=0; m<name_crop.length; m++){
	// Name of the region currently analysed
	filename=name_crop[m];
	
	// Select area of interest
	selectWindow("init");
	setTool("freehand");
	waitForUser("Surrounding "+filename +" area then click on ok");
	roiManager("Add");
	roiManager("Select", m);
	roiManager("Rename", filename);
	run("Duplicate...", "title=Merge_"+filename);
	run("Clear Outside");
	selectWindow("init");
	run("Clear", "slice");
	
	// crop C4
	selectWindow(C[main_channel]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]);
	run("Clear Outside");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C3
	selectWindow(C[main_channel]+"_"+C[2]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[2]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C2
	selectWindow(C[main_channel]+"_"+C[1]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[1]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C1
	selectWindow(C[main_channel]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C2_C1
	selectWindow(C[main_channel]+"_"+C[1]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[1]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C3_C1
	selectWindow(C[main_channel]+"_"+C[2]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[2]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C3_C2
	selectWindow(C[main_channel]+"_"+C[2]+"_"+C[1]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[2]+"_"+C[1]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C4_C3_C2_C1
	selectWindow(C[main_channel]+"_"+C[2]+"_"+C[1]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[2]+"_"+C[1]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
}
}

//////////////////////// Colocalization analysis with 3 channels///////////////////////////////////
if (nbr_of_channel ==3) {

// Colocalization: main channel & channel 2
imageCalculator("AND create 32-bit", C[main_channel]+"_mask",C[1]+"_mask");
selectImage("Result of "+C[main_channel]+"_mask");
rename(C[main_channel]+"_"+C[1]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[1]+".jpeg");

// Colocalization: main channel & channel 1
imageCalculator("AND create 32-bit", C[main_channel]+"_mask",C[0]+"_mask");
selectImage("Result of "+C[main_channel]+"_mask");
rename(C[main_channel]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[0]+".jpeg");

// Colocalization: main channel & channels 2 & 1
imageCalculator("AND create 32-bit", C[main_channel]+"_"+C[0]+"_mask",C[main_channel]+"_"+C[1]+"_mask");
selectImage("Result of "+C[main_channel]+"_"+C[0]+"_mask");
rename(C[main_channel]+"_"+C[1]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[1]+"_"+C[0]+".jpeg");

// For loop for colocalization analysis
for (m=0; m<name_crop.length; m++){
	// Name of the region currently analysed
	filename=name_crop[m];
	
	// Select area of interest
	selectWindow("init");
	setTool("freehand");
	waitForUser("Surrounding "+filename +" area then click on ok");
	roiManager("Add");
	roiManager("Select", m);
	roiManager("Rename", filename);
	run("Duplicate...", "title=Merge_"+filename);
	run("Clear Outside");
	selectWindow("init");
	run("Clear", "slice");
	
	// crop C3
	selectWindow(C[main_channel]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]);
	run("Clear Outside");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C3_C2
	selectWindow(C[main_channel]+"_"+C[1]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[1]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C3_C1
	selectWindow(C[main_channel]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C3_C2_C1
	selectWindow(C[main_channel]+"_"+C[1]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[main_channel]+"_"+C[1]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
}
}

//////////////////////// Colocalization analysis with 2 channels///////////////////////////////////
if (nbr_of_channel ==2) {

// Colocalization: main channel & channel 1
imageCalculator("AND create 32-bit", C[main_channel]+"_mask",C[0]+"_mask");
selectImage("Result of "+C[main_channel]+"_mask");
rename(C[main_channel]+"_"+C[0]+"_mask");
run("Convert to Mask");
run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
Overlay.drawLabels(false);
run("Flatten");
saveAs("jpeg", output+"/"+nameImage+"_"+C[main_channel]+"_"+C[0]+".jpeg");

// For loop for colocalization analysis
for (m=0; m<name_crop.length; m++){
	// Name of the region currently analysed
	filename=name_crop[m];
	
	// Select area of interest
	selectWindow("init");
	setTool("freehand");
	waitForUser("Surrounding "+filename +" area then click on ok");
	roiManager("Add");
	roiManager("Select", m);
	roiManager("Rename", filename);
	run("Duplicate...", "title=Merge_"+filename);
	run("Clear Outside");
	selectWindow("init");
	run("Clear", "slice");
	
	// crop C2
	selectWindow(C[1]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[1]);
	run("Clear Outside");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
	
	// crop C2_C1
	selectWindow(C[1]+"_"+C[0]+"_mask");
	roiManager("Select", m);
	run("Duplicate...", "title="+nameImage+":"+filename+"-"+C[1]+"_"+C[0]);
	run("Clear Outside");
	run("Threshold...");
	setOption("BlackBackground", true);
	run("Convert to Mask");
	run("Analyze Particles...", "size="+min_size+"-Infinity circularity="+min_circularity+"-1.00 show=[Overlay Masks] exclude clear summarize overlay");
}
}

 /////////////////////////////////////////////////////////////////////////////////////////////////////

selectWindow("Summary");
saveAs("results", output_result+"/"+"counting_results_"+nameImage+format);

selectWindow(nameImage);
roiManager("measure");

selectWindow("Results");
saveAs("results", output_result+"/"+"area_results_"+nameImage+format);

selectWindow("Log");
saveAs("text", output_result+"/"+"resum.txt");

roiManager("Save", output+"/RoiSet.zip");
roiManager("reset")


close("Results");
close("Summary");
close("Log");
close("counting_results_"+nameImage+format);

   macro "Close All Windows" { 
      while (nImages>0) { 
          selectImage(nImages); 
          close(); 
      } 
  }

