/*
 * ImageJ/Fiji macro (ColArea2D, helper): window layout.
 *
 * This macro is part of the code shared with the publication:
 *   Hisler et al. "The livebearers platyfish and swordtails partially
 *   regenerate their hearts with persistent scarring".
 * It is shared as is, for transparency and reproducibility.
 *
 * Defines helper functions to place the Fiji windows at fixed positions on
 * the screen: moveWin(name, x, y) moves one window if it is open, and
 * initializePositions() computes positions from the screen size for the main
 * Fiji window, Brightness/Contrast, Threshold, Log and ROI Manager, and the
 * position used for images (imageX, imageY).
 *
 * Called by: Macro_protein_area_analysis_final_v10.ijm (at start-up).
 * Location: Fiji.app/ColArea2D/function/setWindowsLocation.ijm
 *
 * License: MIT (see the LICENSE file)
 * SPDX-License-Identifier: MIT
 */

// Global variables for image position
var imageX, imageY;

// Function to move windows
function moveWin(name, xloc, yloc) {
    if (isOpen(name)) {
        selectWindow(name);
        setLocation(xloc, yloc);
    }
}

// Function to initialize positions
function initializePositions() {
    // Get screen dimensions
    var screenWidth = screenWidth();
    var screenHeight = screenHeight();

    // Set positions for different windows
    var mainX = screenWidth - 400; // Top right corner
    var mainY = 0;
    var dialogX = mainX + 400; // Right of the main window
    var dialogY = 0;
    var bcX = mainX;
    var bcY = screenHeight / 2;
    var thresholdX = bcX + 200; // Right of B&C
    var thresholdY = bcY;
    var logX = bcX;
    var logY = bcY + 200; // Below B&C and Threshold
    imageX = screenWidth / 2 - 200; // Center of the screen
    imageY = screenHeight / 2 - 200;
    var roiManagerX = 0; // Middle left of the screen
    var roiManagerY = screenHeight / 2 - 100;
    var secondScreenX = screenWidth; // Second screen
    var secondScreenY = 0;

    // Move windows to desired positions
    moveWin("Fiji", mainX, mainY);
    moveWin("B&C", bcX, bcY);
    moveWin("Threshold", thresholdX, thresholdY);
    moveWin("Log", logX, logY);
    moveWin("ROI Manager", roiManagerX, roiManagerY);
}