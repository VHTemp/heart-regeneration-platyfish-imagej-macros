/*
 * ImageJ/Fiji macro (ColArea2D, helper): control image of the zones of interest.
 *
 * This macro is part of the code shared with the publication:
 *   Hisler et al. "The livebearers platyfish and swordtails partially
 *   regenerate their hearts with persistent scarring".
 * It is shared as is, for transparency and reproducibility.
 *
 * Expects the image "init" to be open and the zones of interest to be in the
 * ROI Manager. It converts "init" to RGB (Flatten), measures the area of each
 * zone (Results table), and draws the outline and the name of each zone on the
 * image, each zone in its own colour from the colour-blind-friendly palette
 * (obtained from setBlindnessColor.ijm). Line width and font size are scaled
 * to the size of the image.
 *
 * Called by: Macro_protein_area_analysis_final_v10.ijm, which then saves the
 * image (<image>_ZoneOfInterest.jpeg) and the areas (AOI_area_<image>.csv).
 * Uses: Fiji.app/ColArea2D/function/setBlindnessColor.ijm
 * Location: Fiji.app/ColArea2D/function/DrawAreaOfInterest.ijm
 *
 * License: MIT (see the LICENSE file)
 * SPDX-License-Identifier: MIT
 */

functionPath = getDirectory("imagej") + "ColArea2D" + File.separator + "function"+ File.separator;

	//-- Create an Image of the whole section showing the region of interest use for quantification
		// setup environment
			// Reinitialized tables and ROI manager
		run("Clear Results");
		close("Results");
		close("Summary");
		close("Log");
			
		// Transform image in RGB
			selectImage("init");
			run("Flatten");
			selectImage("init");
			close();
			selectImage("init-1");
			rename("init");
			selectImage("init");
	
		// Get image dimensions
			width = getWidth();
			height = getHeight();

		// Calculate scaling factor (adjust the divisor to fine-tune the scaling)
			scaleFactor = Math.sqrt(width * width + height * height) / 5656;

			// Set line width
			lineWidth = Math.round(scaleFactor * 15);
			run("Line Width...", "line="+lineWidth);

			// Set font size and alignment to center
			fontSize = Math.round(scaleFactor * 70);
			setFont("Arial", fontSize, "antialiased");
			setJustification("center");
				
			// Set Up roiManager and Measure
			run("Set Measurements...", "area display redirect=None decimal=2");
			n = roiManager("count");
			
			// Set up color use to draw ROI and write ROI name
			color = runMacro(functionPath+"setBlindnessColor.ijm", n+",hex");
   			color = split(color, ";");
    		
    		// Make rectangle required to better labbeled the different roi, see for loop bellow.
			makeRectangle(0, 0, width, height);
			roiManager("add");
			n2 = roiManager("count")-1;
    		
    		roiManager("deselect");
			// Start loop to draw ROI, write the name of ROI and measure ROI
			for (i = 0; i < n; i++) {
				roiManager("select", i);
				
				// Measure ROI
				roiManager("Measure");
				
				// Get ROI bounds and name
				getSelectionBounds(x, y, roiWidth, roiHeight);
				nameAOI = Roi.getName;
				hexValue = color[i];

        		Color.setForeground(hexValue);
				
				//-- Set the middle of the ROI where the text will be written
				// Calculate center of ROI
				centerX= x + roiWidth*scaleFactor*0.65;
				centery = y + roiHeight/2;
	
				// Draw the label at the top-left corner of the ROI
	    		drawString(nameAOI, centerX, centery);
			
				roiManager("select", newArray(i,n2));
				roiManager("XOR");
				roiManager("draw"); 
			};
			
	roiManager("deselect");
	roiManager("select", n2);
	Color.setForeground("black");
	roiManager("draw"); 
	roiManager("select", n2);
	roiManager("delete");