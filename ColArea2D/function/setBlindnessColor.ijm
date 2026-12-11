/*
 * ImageJ/Fiji macro (ColArea2D, helper): colour-blind-friendly colours.
 *
 * This macro is part of the code shared with the publication:
 *   Hisler et al. "The livebearers platyfish and swordtails partially
 *   regenerate their hearts with persistent scarring".
 * It is shared as is, for transparency and reproducibility.
 *
 * Argument (passed by runMacro): "n,type"
 *   n    = number of colours wanted (at most 14, the number of colours in the table);
 *   type = "rgb" or "hex".
 * Reads Fiji.app/ColArea2D/color/Blindness_color.csv and returns the first n
 * colours of the table:
 *   - "rgb": "R1;R2;...;G1;G2;...;B1;B2;..."
 *   - "hex": "#HEX1;#HEX2;..."
 *
 * Called by: DrawAreaOfInterest.ijm (type "hex").
 * Location: Fiji.app/ColArea2D/function/setBlindnessColor.ijm
 *
 * License: MIT (see the LICENSE file)
 * SPDX-License-Identifier: MIT
 */

arg = getArgument();
arg = split(arg, ",");
a=arg[0];
typeValue=arg[1];

// Load Blindness color and arrange the table for reading.
BlindnessColorTable = getDirectory("imagej") + File.separator + "ColArea2D" + File.separator + "color" + File.separator + "Blindness_color.csv";
lines = split(File.openAsString(BlindnessColorTable), "\n");

if (typeValue == "rgb") {

	r=newArray();
	g=newArray();
	b=newArray();

	for (i = 0; i < a; i++) {
		if (i >= 0 && i < lines.length) {
			x=i+1;
			values = split(lines[x], ";");
			rValue = values[1]; 
			r[i] = rValue;
			gValue = values[2];
			g[i] = gValue;
			bValue = values[3];
			b[i] = bValue;
		
	}
	}

	RString = arrayAsString(r);
	GString = arrayAsString(g);
	BString = arrayAsString(b);

	ColorValue = toString(RString +";"+GString +";"+ BString);
	return ColorValue;

} else if (typeValue == "hex") {
	
	hex = newArray();
	
	for (i = 0; i < a; i++) {
	if (i >= 0 && i < lines.length) {
		x=i+1;
		values = split(lines[x], ";");
		hexValue = values[4];
		hex[i] = hexValue;
	}
	}
	
	hexString = arrayAsString(hex);
	return hexString;
}


// function

function arrayAsString (array) {
	string = "";
	n = array.length;
	
	for (j = 0; j < n; j++) {
		if (j > 0) {
		string+=";";
		}
		string += array[j];
	}
		return string;
}
