# DOS65 Image Manager

Working with a system like DOS65 confronts you with interesting challenges if you want to use its files in a modern PC environment. Floppy drives are now quite old-fashioned, and their reliability was already a problem in the old days. Old floppies and old drives wear out, and new drives and floppies are hard to obtain.

The second challenge on retro systems is getting data out of non-standard file systems. The DOS65 file system is not compatible at all with, for example, MS-DOS FAT, or with any other known file system. Luckily DOS65 uses standard MFM, so raw access to the sector data is possible, and that makes floppy emulation hardware usable.

## HxC2001 virtual floppy drive

I have found and developed a comfortable method to avoid the floppy blues. The physical problem is solved by a device called the [HxC2001](http://hxc2001.com/), which emulates one or two floppy drives and stores the data on an SD card. The DOS65 file system can then be accessed by my program, DOS65ImageManager, on the PC, reading the virtual floppy image from the SD card.

![HxC2001 floppy emulator](20160304_152932_HDR.jpg)

The [HxC2001](http://hxc2001.com/) is a small device, as you can see in the photo above. The SD card goes in the front connector. With the buttons and the display you select a virtual floppy image (a file on the SD card) as the first or second floppy drive. Jumpers on the back, next to the standard 34-pin floppy connector, select whether it acts as drive 0..3.

DOS65 can boot from the HxC2001 and show two virtual floppy drives, or use it as one virtual floppy drive combined with a physical floppy drive. Very flexible, with the right jumper setting.

### Copying 3.5" floppies to the SD card

The HxC2001 is easy to add as a second drive to Andrew Gregory's DOS65 system, since the external 5¼" drive connects at the back with a standard 34-pin cable connector. The HxC2001 then appears as drive `1:` and is a DSDD drive as far as DOS65 knows. This makes it possible to transfer all files on the 3.5" floppies to the SD card. The solid state disk in the Andrew Gregory system, a 128K third drive `2:`, makes this easy:

1. Boot DOS65 from a DOS65 floppy.
2. Copy the `COPY` and `FORMAT` programs to the solid state drive `2:`.
3. Change the virtual floppy in HxC2001 drive `1:` to an empty image.
4. Run `COPY` and `FORMAT` from drive `2:` to copy all files from the 3.5" floppy in drive `0:` to the virtual floppy image in drive `1:`.
5. Repeat steps 1 to 4 for every 3.5" floppy.

### Copying 5¼" floppies to the SD card

The HxC2001 can also act as drive `0:`, with the external 5¼" drive as drive `1:`. This makes it possible to transfer all files on the 5¼" floppies to the SD card:

1. Boot DOS65 from a DOS65 virtual image.
2. Copy the `COPY` and `FORMAT` programs to the solid state drive `2:`.
3. Change the virtual floppy in HxC2001 drive `0:` to an empty image.
4. Run `COPY` and `FORMAT` from drive `2:` to copy all files from the 5¼" floppy drive to the virtual floppy image in drive `0:`.
5. Repeat steps 1 to 4 for every 5¼" floppy.

### Exporting the image to a raw disk dump

Now we have image files in HxC2001 format on the SD card. The format is well defined but quite complex to work with. Fortunately the HxC2001 comes with a program to manage the virtual floppy images and export them to a data dump of the sectors.

![HxC Floppy Emulator software](HxCFloppyEmulator.jpg)

The first step to read the files on the PC is to load the HxC2001 image file (`.hfe`) and export it to a raw disk dump (`.IMG`) with the export facility. This IMG file is simply a dump of all sectors in all tracks on all sides of the floppy. It is exactly the same physical format DOS65 sees on the floppy drive, and the file system can be deduced from the DOS65 specification.

## DOS65ImageManager

> [!NOTE]
> The program assumes the floppy image was formatted on the DOS65 system as double sided, double density, 80 tracks, interleave factor 3. This gives 32 sectors per track (16 per side). Other formats will either crash the program or, hopefully, tell you they are not supported!

With the help of the DOS65 file system documentation and some experiments, I wrote a program to show the directory of DOS65 floppy images and extract their files. DOS65ImageManager is written in platform-independent Lazarus/Free Pascal, so it runs on Windows and on a Linux desktop. Build it yourself from the sources in this repository; a Windows executable is included in the [v1.3 archive](http://retro.hansotten.nl/uploads/dos65/DOS65ImageManagerv13.zip).

Andrew Gregory wrote a document about the DOS65 file system while implementing his solid state silicon disc system. I updated it when I wrote this program, as it was incomplete in some TrackSectorList details. [Read the updated document (PDF, zipped)](http://retro.hansotten.nl/uploads/dos65/discv11.zip).

The program lets you inspect the contents of a floppy image. After loading the directory, you can extract one or all files to a directory on the PC. It only reads images; it does not write them!

Some limitations, due to the differences between the platforms:

- Characters in file names are limited to `A..Z`, `a..z` and `0..9`, to avoid illegal names on the host.
- An options page controls how text files (called ASCII in DOS65) are treated, since they are CR based. DOS/Windows uses CR+LF, Unix uses LF.
- Some DOS65 text files contain escape sequences, e.g. for bold printing, and there can be other non-printing characters. These can be stripped with the option *StripNonPrinting*.
- The default is DOS/Windows line endings with *StripNonPrinting* on.

*Save All Files* produces a directory with the DOS65 files, including subdirectories A..G if present. The directory also contains a log file, like this:

```
DOS65 disc name = dos6503
Tracks = 80
Cylinders = 32
Sectors per cylinder = 16
Not bootable
Double Sided Double Density 80 tracks 640K interleave factor 3
1 drivers.MAC ASCII Size=2464 Beginaddr=0000 Runadr=0000
2 syshavi.MAC ASCII Size=051F Beginaddr=0000 Runadr=0000
...
```

## Screenshots

![DOS65ImageManager screenshot 1](DOS65ImageManager1.jpg)

![DOS65ImageManager screenshot 3](DOS65ImageManager3.jpg)

![DOS65ImageManager screenshot 4](DOS65ImageManager4.jpg)

![DOS65ImageManager screenshot 6](DOS65ImageManager6.jpg)
