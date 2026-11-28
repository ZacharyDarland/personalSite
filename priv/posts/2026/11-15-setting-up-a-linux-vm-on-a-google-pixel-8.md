%{
  title: "Setting up a Linux VM on a Google Pixel 8",
  tags: ~w(linux android pixel-8 vm docker),
  description: "Found a working solution after a few false starts. Detailed within.",
  canonical_url: "https://zacharydarland.com/blog/setting-up-a-linux-vm-on-a-google-pixel-8"
}
---

This will be a short story followed by a guide on how on what actually ended up working.

## The steps I Took

It started out when I upgraded my phone. The screen was iffy and I simply couldn't trust it to work when I needed it. This seemed like a perfect setup for a low power use headless server. It's a google pixel phone, I've heard you can install other operating systems on these phones. After looking at my options, it did appear as though mobian, ubuntu touch, and sailfish OS weren't really great options for this project. The projects are mostly geared towards much older phones and had some issues working.

## Android Terminal App

The choice was the pixel terminal. Pixel phones have a built-in debian virtual machine in an app named terminal, the option for which is listed in the developer options. 

This seemed like it was going to be an easy win, but it had some caveats that made this less than optimal for my use case.

After I got tailscale and docker set up, I was able to install coolify, but the application would crash every time I began to install n8n.

I did a little research and found that android kills processes based on a child process count, based on power preservation, and based on memory usage.

I disabled child process restrictions in the developer settings and changed the battery usage setting from allowed to unrestricted. I also enabled the stay awake option.

It still crashed.

I did more research and found that memory was the more likely issue. I watched in btop that the available memory would get low before the app crashed. I increased the memory, but it still wouldn't deploy. I allocated a swap file manually, but no matter what I set the swappiness to, it wouldn't get used at all.

I did a little more research and I was informed through a source I cannot find at time of writing that there are built-in restrictions for this app. There was a hard limit of 4.0 G of memory and swap was disabled. 

I moved on to the next potential solution

## Termux + root 

I downloaded the stock firmware for the particular model of phone at its android version and patched it with Magisk, then patched the image into with android debug tools from the linux command line.

There was then the issue of making docker work. 

I tried a number of different things, but had I done a little more thorough of an investigation ahead of time, I would've discovered that there is an underlying architectural issue that prevents running docker in an android system. I tried mimicking a standard environment with proot, but it wouldn't work.

I tried finding special scripts and installing different packages with termux's pkg command, but I had to find a different solution.

## Podroid

I looked around for another solution and eventually settled on an app called podroid. It's an app that packs an alpine environment, a full virtual machine without artificial restrictions like the built-in terminal app has. The only caveat about this app was it was painfully slow.

The podroid documentation specified that there were two backends supported, qemu and avf. It was currently using qemu, which is pure software emulation. There are two adb commands provided to give the particular permissions needed. Since the device is already rooted, I just ran the commands as root inside termux. Podroid was able to use the avf backend and was then reasonably quick. I was able to install docker, n8n and any other service I required.

The podroid documentation specified that there were two backends supported, qemu and avf. It was currently using qemu, which is pure software emulation. There are two adb commands provided to give the particular permissions needed. Since the device is already rooted, I just ran the commands as root inside termux. Podroid was able to use the avf backend and was then reasonably quick.


## Finished setup

I now have a pixel 8 running an alpine vm which serves jellyfin over tailscale to my networked devices. I have a cloudflare tunnel on the same vm, to access the service on non networked devices over a url. I can use Arcane to manage additional services as I need.

I want to point out that this is a very abridged story that was told from memory. There was a lot of trial and error and research put into this project for something that shouldn't have been so difficult to implement. It's a nine core device with 8 GB of ram. We can get most of that back with this setup.

## Setup Guide from Zero
From this point, we can assume that you have a pixel 8 either rooted or able to use the android debugging bridge to configure.

Enter the developer options (if you haven't already accessed them) by going to settings, about phone and pressing build number until the popup informs you you're a developer. Under Settings -> System -> Developer Options, press Stay awake, usb debugging, and disable child process restrictions. You can disable screen share protections while you're here if that fits your use case.

Install the tailscale app from the regular google play store. Sign into it with your tailnet id if you want. (I personally run tailscale on both the host and guest OSs in this setup.)

From here you will want to side load f droid. 

At the time of writing this is the url for its github page: https://github.com/f-droid/fdroidclient

I would recommend the application acca from the f droid store, it manages battery charge if your device is rooted.
If desired, you could also download termux from here and you can download Magisk if you want to root your device. (not covered in this guide)

The commands to grant permissions to podroid from a computer with the android debug bridge installed.

Plug the phone in and activate usb debugging from the phone. From the terminal run these commands:

```
adb shell pm grant com.excp.podroid android.permission.MANAGE_VIRTUAL_MACHINE
adb shell pm grant com.excp.podroid android.permission.USE_CUSTOM_VIRTUAL_MACHINE
```

You can just run the commands without adb shell from a root terminal, if you go that route.

Under Settings -> Advanced Settings, you'll want to set the extra kernel cmdline arguments to 
```
loglevel=1 quiet mitigations=off arm64.nompam
```

From there I like to set up the VM with these settings:  
RAM: 4GB  
CPU Cores: 8  
Bandwidth Limit: Unlimited  
Storage: 32 GB  
Start VM on Boot: (Checked)  
SSH: (Checked)  
Downloads Sharing: (Checked)  
Advanced -> Backend: AVF  

From here,  I like to leave the phone plugged into a computer, with a screenshot of a black screen displayed, on a gallery app like simple gallery or fossify gallery, where you can view the photo full screen without ui elements present. 

From there you have a perfectly usable alpine vm with 8 cores and 4GB ram at your disposal. It doesn't die when it uses all of its ram. It boots when the phone boots. I use mine to run a jellyfin server I don't want on my slightly larger machine.

Hope this saved somebody some time and stress
