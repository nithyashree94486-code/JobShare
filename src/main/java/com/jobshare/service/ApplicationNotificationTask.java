
package com.jobshare.service;

public class ApplicationNotificationTask implements Runnable {

    private int jobId;
    private String seekerName;

    public ApplicationNotificationTask(int jobId, String seekerName) {
        this.jobId = jobId;
        this.seekerName = seekerName;
    }

    @Override
    public void run() {

        System.out.println("----- JobShare Notification -----");

        System.out.println(
                "New application received from: " + seekerName);

        System.out.println(
                "Job ID: " + jobId);

        System.out.println(
                "Application notification processed in background.");

        System.out.println("---------------------------------");
    }
}
