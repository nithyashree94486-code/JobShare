
package com.jobshare.service;

public class ShiftMatchingService {

    public String getRecommendedShift(String preferredShift) {

        if (preferredShift == null) {
            return "No preference available";
        }

        switch (preferredShift.toLowerCase()) {

            case "first":
                return "First Shift";

            case "second":
                return "Second Shift";

            case "either":
                return "Both Shifts";

            default:
                return "No preference available";
        }
    }
}
