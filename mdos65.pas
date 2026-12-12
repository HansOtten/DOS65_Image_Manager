unit mdos65;

(* DOS65 Imagemanager

   Reads DOS65 images to files including subdirectories

   V1.2 MArch 2016

   All rights reserved, license LGPL *)



{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, Menus,
  StdCtrls, LCLType, mdosoptions ;

type

  { TMainForm }

  TMainForm = class(TForm)
    Bnumber: TLabel;
    MOptions: TMenuItem;
    Savenumber: TEdit;
    MainMenu: TMainMenu;
    MAbout: TMenuItem;
    Infomemo: TMemo;
    MCLose: TMenuItem;
    MSaveOneFile: TMenuItem;
    SelectSaveFile: TSaveDialog;
    ShowDirectory: TMenuItem;
    MSaveAllFiles: TMenuItem;
    MImage: TMenuItem;
    MImageInfo: TMenuItem;
    MExit: TMenuItem;
    MFiles: TMenuItem;
    MOpenImage: TMenuItem;
    OpenImage: TOpenDialog;
    SelectFilesDirectory: TSelectDirectoryDialog;
    procedure FormCreate(Sender: TObject);
    procedure MaboutClick(Sender: TObject);
    procedure InfomemoChange(Sender: TObject);
    procedure MCLoseClick(Sender: TObject);
    procedure MOptionsClick(Sender: TObject);
    procedure MSaveOneFileClick(Sender: TObject);
    procedure MSaveAllFilesClick(Sender: TObject);
    procedure MExitClick(Sender: TObject);
    procedure MImageInfoClick(Sender: TObject);
    procedure MOpenImageClick(Sender: TObject);
    procedure SavenumberChange(Sender: TObject);
    procedure SavenumberExit(Sender: TObject);
    procedure ShowDirectoryClick(Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

const

   {$IFDEF Windows}
   fileseparator = '\' ;
   {$ENDIF}
   {$IFDEF Unix}
   fileseparator = '/' ;
   {$ENDIF}

  sectorlength = 256 ;
  versioninfo = 'DOS65 Image manager Version 1.3 Hans Otten 29 march 2016' ;
  SSDD40 = 163840 ;
  SSDD80 = 327680 ;
  DSDD80 = 655360 ;
  (* tables for physical to logical and vice versa, based on interleave factor 3 *)
                                          (*     1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16
                                                17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32  *)
  LogicalToPhysical : array[1..32] of integer =( 1, 4, 7,10,13,16, 3, 6, 9,12,15, 2, 5, 8,11,14,
                                                17,20,23,26,29,32,19,22,25,28,31,18,21,24,27,30) ;
                                          (*     1  2  3  4  5  6  7  8  9  A  9  B  C  D  E  F
                                                10 11 12 13 14 15 16 17 18 19 1A 1B 1C 1D 1E 1F *)
                                          (*     1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16
                                                17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32  *)
  PhysicalToLogical : array[1..32] of integer =( 1,12, 7, 2,13, 8, 3,14, 9, 4,15,10, 5,16,11, 6,
                                                17,28,23,18,29,24,19,30,25,20,31,26,21,32,27,22);

  filecharset : set of char = ['A'..'Z','a'..'z','0'..'9','.'] ;

type

   Ttsa = record
            track  : byte ;
            sector : byte ;
   end;

  (* first and next tsl sectors, one first sector per file as pointed by directory entry
  First TSL sector
  name type description
  0 ftsl tsa  next tsl sector, zero if none
  2 btsl tsa  previous
  4 filemode byte 00 = default, 01 ascii 10 binary c tokens
  5 dblk byte directory sector number
  6 dpos byte position in sector 0..15
  7 stad load address of file of default type, not for binary files
  9 rnad run address of default file
  11 flln length of file, determines nr of valid bytes in last datasector
  12 vers version number of file
  13 credat creation date
  16 moddat date of last modification
  32 list of tsa's of data sectors, zero tsa on end of file otherwise list ends at end of sector

  Next tsl sector
  0 ftsl tsa  next tsl sector, zero if none
  2 btsl tsa  previous
  4 tsa's of data sectors,  zero tsa on end of file otherwise list ends at end of sector  *)

  TFirstTSL = record
                nextftsl : Ttsa;
                filemode: byte ;
                stad:  word ;
                rnad : word ;
                flln : integer ;
              end ;

  (* derived from dvar.mac *)

  Tbootsectorinfo = record
      (*           sstab        : array[1..32] of byte;  lookup table   *)
      (*           smode        : byte ;                  (bit 8 lookup side via 0  32 *)
                   smtrk        : byte ;                (* tracks 33 *)
                   smcil	: byte ;		(* sectors/cylinder  34 *)
                   smsec	: byte;		        (* sectors/cylinder/side 35 *)
      (*           sbpat	: array[1..4] of byte;	   bit map pattern 36 *)
      (*           sacnt	: byte ;                   nr sectors each bit total two sides 40 *)
      (*           ssht	        : byte ;		   shift factor map / physical track 41 *)
      (*           stbas	: byte ;		   tsl sector allocation start 42 *)
      (*           stbam	: byte ;		   tsl bit map 43 *)
      (*           sdbas	: byte ;		   data sector allocation start  44 *)
      (*           reserved     : array[1..3] of byte;     reserved   45*)
                   sboot        : Ttsa ;           	(* boot tsl address  msb first 48 *)
                   Atsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  50 *)
                   Btsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  52 *)
                   Ctsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  54 *)
                   Dtsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  56 *)
                   Etsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  58 *)
                   Ftsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  60 *)
                   Gtsa	        : Ttsa ;                (* directory start ts address 51 2 per dir  62 *)
                   sname	: array[1..24] of byte ;(* disc name, zero terminated 64 *)
      (*           scdat        : array[1..4] of byte ;	  creation date 88 *)
      (*           smdat        : array[1..4] of byte ;   modified date 92 *)

                   (* bitmap follows. 64 bytes significant for 128K disc
                      Unused bytes must all be zero.
                      Each bit represents occupancy of one sector. 96 *)
                   sbmap	: array[1..144] of byte ;(* bitmap  *)
                end ;

  TdirectoryEntry = record
                      subdir   : string ;
                      filename : string ;
                      tsa      : Ttsa ;
                      FirstTSL : TFirstTSL ;
                end ;

var
  MainForm: TMainForm;
  Savedirectory,
  SaveFilename,
  ImageFileName : string ;

  SaveImagefile,
  Imagefile : file of byte  ;

  Logfile: text ;

  imagename : string ;
  DirectoryIsloaded,
  ImageFileIsOpen : boolean ;
  Floppydisksize : integer ;
  FirstSector : array[0..sectorlength -1] of byte ;
  BootsectorInfo  : TbootsectorInfo ;

  disk : array [0 .. DSDD80 -1] of byte ;
  directory : array[1..1000] of TdirectoryEntry ;
  directorycount : integer  ; (* keep track of nr files in directory list *)
  IsDir : array[1..7] of boolean ;

implementation

{$R *.lfm}

{ TMainForm }


procedure Init ;

begin

  ImageFileIsOpen := false ;
  DirectoryIsLoaded := false ;
  directorycount := 0 ;

end ;

function SectorPhys(logsector: byte) : byte ;

  begin

     SectorPhys :=  LogicalToPhysical[logsector] ;

  end;

function tsaPosinFile (track, sector : byte) : integer ;

  (* track 0..79, sector 1..16, disk starts at 0 *)

begin

   tsaPOSinFile := (track) * (bootsectorinfo.smcil * 256) + (sector-1) * 256 ;

end ; (* tsaOffseetinFile *)

function SaveDOS65file(directorynr: integer ; Savefilename: string) : boolean ;

  (* to be called with a loaded and valid directory entry number and a valid Savefilename *)

var

  ntsa: Ttsa ;
  addressdatasector,
  addressTSLsector : integer ;
  lastsectorsize,
  thisfilesize: integer ;
  SkipEsc,
  IsAscii,
  lasttsa : boolean ;


  procedure GetFiledataFromTSL(offsetinTSL : integer) ;

  var
    cnt,
    tsacnt : integer ;
    ctsa: Ttsa ;

    procedure WriteByteToFile ;

    var
      byt : byte ;

    begin

      byt := disk[addressdatasector + cnt] ;
      if not ISascii
        then
          write(SaveImageFile, byt)
        (* ASCII file handle end of line choices and skip esc *)
      else if SkipEsc (* skip this char since it followes an escape char *)
        then
          skipEsc := false
      else if (byt = $0D)
        then
          case asciichoice of
            CDOS65: write(SaveImageFile, byt ) ;
            CDOS  : begin
                      write(SaveImageFile, byt ) ;
                      write(SaveImageFile, $0A) ;
                    end ;
            CUNIX : write(SaveImageFile, $0A) ;
          end
      else if not StripNonPrinting or (byt = $09) (* let TAB and all chars go trough *)
        then
          write(SaveImageFile, byt)
      else if (byt = $1B) (* escape *)
        then
          SkipEsc := true
      else if (byt) >= ord(' ')  (* only printable *)
        then
          write(SaveImageFile, byt) ;

    end ; (* WriteByteToFile *)


  begin

    SkipEsc := false ;
    tsacnt := 0 ;
    lasttsa := false ;
    ctsa.track := disk[addressTSLsector + offsetinTSL]  ;
    ctsa.sector := disk[addressTSLsector + offsetinTSL + 1] ;
    while (not lasttsa) and (tsacnt < (256 - offsetinTSL)) do
      begin
        addressdatasector :=  tsaPosinFile(ctsa.track, SectorPhys(ctsa.sector) );

        (* look at next tsa in tsl *)
        tsacnt := tsacnt + 2 ;
        (* check if still in tsl *)
        if tsacnt < (256 - offsetinTSL) then
          begin
            (* check if next tsa is zero, end of list *)
            ctsa.track := disk[addressTSLsector + offsetinTSL + tsacnt] ;
            ctsa.sector := disk[addressTSLsector + offsetinTSL + 1 + tsacnt] ;
            (* check if end of tsa list *)
            lasttsa := (ctsa.track = 0) and (ctsa.sector = 0) ;
          end ;
        if lasttsa
          then
            for cnt := 0 to lastsectorsize -1 do
              WriteByteToFile
          else
            for cnt := 0 to sectorlength -1 do
              WriteByteToFile  ;
      end ;

end ; (* GetFiledataFromTSL *)

begin

  (* open image file to write *)
   AssignFile(SaveImageFile, Savefilename) ;
   try
     rewrite(SaveImageFile) ;
   except
     on E: EInOutError do
       begin
         ShowMessage('Error opening file' + E.Message) ;
         SaveDOS65file := false ;
         exit ;
       end ;

   end;

   with directory[directorynr] do
     begin
       (* get filesize from directory entry *)
       thisfilesize := firstTSL.flln ;
       IsAscii := ((firstTSL.filemode and 3) = 1) ;
       SaveDOS65file := true ;
       if thisfilesize = 0
            then
              exit ;
       lastsectorsize := (thisFileSize mod sectorlength) ;

       (* get file data from tsl *)
       addressTSLsector :=  tsaPosinFile(tsa.track, SectorPhys(tsa.sector) ) ;

       (* tsa data sectors start at $20 in firsttsl, 4 at next tsl's *)
       GetFiledataFromTSL($20) ;
       while (not lasttsa) do
         begin
           (* get address of next tsl sector *)
            ntsa.track := disk[addressTSLsector] ;
            ntsa.sector := disk[addressTSLsector + 1] ;
            addressTSLsector :=  tsaPosinFile(ntsa.track, SectorPhys(ntsa.sector) ) ;
            GetFiledataFromTSL(4) ;
          end ;
     end ;

   Closefile(SaveImageFile) ;
   SaveDOS65file := true ;

end;

procedure TMainForm.MExitClick(Sender: TObject);
begin
   Close ;
end;



procedure TMainForm.MImageInfoClick(Sender: TObject);

var
  k : byte ;
  bytecount: integer ;

  disktype  : string ;

  procedure CheckIfsubdir(tsa : Ttsa ; subdir : char ) ;


    begin

       if (tsa.track > 0) or (tsa.sector > 0)
         then
           Infomemo.Lines.Add('Subdirectory ' +  subdir + ' has files, tsa = ' +
           inttostr(tsa.track) + ' ' + inttostr(tsa.sector) ) ;

    end ; (* CheckIfSubDir *)

begin

   Infomemo.Lines.Clear ;
   if not ImageFileIsOpen
     then
       ShowMessage('Image file not loaded')
     else
       begin
         with BootsectorInfo do
           begin
             Infomemo.Lines.add('Image file ' + ImageFilename) ;

             (* Show disk info *)
             imagename := '' ;
             for bytecount := 1 to 24 do
               begin
                 k := sname[bytecount] ;
                 if k > 31
                   then
                     imagename := imagename + chr(k) ;
               end;

             Infomemo.lines.Add('Disc name = ' + imagename) ;
             Infomemo.Lines.add('Tracks = ' + IntTostr(smtrk)) ;
             Infomemo.Lines.add('Cylinders = ' + IntTostr(smcil)) ;
             Infomemo.Lines.add('Sectors per cylinder = ' + IntTostr(smsec)) ;
             if (sboot.track > 0) or (sboot.sector > 0)
               then
                 Infomemo.Lines.add('Bootable, link = ' + IntTostr(sboot.track) + ' ' + IntTostr(sboot.sector))
               else
                 Infomemo.Lines.add('Not bootable') ;
             if floppydisksize = SSDD40
               then
                 disktype := 'Single Sided Double Density 40 tracks 160K'
             else if floppydisksize = SSDD80
               then
                 disktype := 'Single Sided Double Density 80 tracks 320K'
             else if floppydisksize = DSDD80
               then
                 disktype := 'Double Sided Double Density 80 tracks 640K' ;
             Infomemo.Lines.Add(disktype + ', size = ' + IntToStr(floppydisksize)) ;

             (* Show directories if any *)
             CheckIfsubdir(ATsa, 'A') ;
             CheckIfsubdir(BTsa, 'B') ;
             CheckIfsubdir(CTsa, 'C') ;
             CheckIfsubdir(DTsa, 'D') ;
             CheckIfsubdir(ETsa, 'E') ;
             CheckIfsubdir(FTsa, 'F') ;
             CheckIfsubdir(GTsa, 'G') ;

           end ;
       end;
end ;

procedure TMainForm.FormCreate(Sender: TObject);

var
  cnt : integer ;

begin
    Init ;
   Infomemo.Clear ;
   Infomemo.Lines.Add(VersionInfo) ;
   Infomemo.Lines.Add(' ') ;
   Infomemo.Lines.Add('Steps to extract files from DOS65 image: ') ;
   Infomemo.Lines.Add('1. Get a floppy image file, type .IMG, raw dump') ;
   Infomemo.Lines.Add('   Only supported is 80 tracks, 16 sectors, interleave 3') ;
   Infomemo.Lines.Add('2. File - Open Image ') ;
   Infomemo.Lines.Add('3. (Optional) Image - Image Info ') ;
   Infomemo.Lines.Add('4. Image - Load directory') ;
   Infomemo.Lines.Add('   Note the number in front of the name') ;
   Infomemo.Lines.Add('5. File - Save One file by selecting the number') ;
   Infomemo.Lines.Add('6. Save all files in subdirectory choosen') ;
   Infomemo.Lines.Add(' ') ;

   Bnumber.visible := false ;
   savenumber.visible := false ;
   asciichoice := CDOS ; (* default conversion to DOS/Windows, CR -> CR + LF *)
   StripNonPrinting := true ;
   WarningExistDir := true ;
   for cnt := 1 to 7 do
     IsDir[cnt] := false ;

end;


procedure TMainForm.MaboutClick(Sender: TObject);
begin
  ShowMessage(VersionInfo) ;
end;

procedure TMainForm.InfomemoChange(Sender: TObject);
begin

end;

procedure TMainForm.MCLoseClick(Sender: TObject);
begin
  if ImageFileIsOpen
    then
      begin
        CloseFile(imagefile) ;
        Init ;
        mainform.caption := 'DOS Image manager ' ;

        Infomemo.clear ;
      end ;

end;

procedure TMainForm.MOptionsClick(Sender: TObject);
begin


  Foptions.showmodal ;


end;

procedure TMainForm.MSaveOneFileClick(Sender: TObject);


begin

  (* is there anything to save? *)
  if not ImageFileIsopen
    then
      ShowMessage('No image file loaded')
    else
      if not DirectoryIsloaded
          then
            ShowMessage ('No Image directory loaded')
          else
            begin
              (* get filenumber to save *)
               savenumber.text := '' ;
               Bnumber.visible := true ;
               savenumber.visible := true ;
             end;
    (* now continue in Click on Savenumber edit *)

end;

procedure TMainForm.MSaveAllFilesClick(Sender: TObject);

var


  modestring,
  infostring,
  subdirfilename : string ;
  fmode,
  dircnt,
  filecnt : integer ;
  bytecount,
  k : integer ;
  imagename,
  logfilename : string ;


begin

  if not ImageFileIsopen
    then
      ShowMessage('No image file loaded')
    else
      if not DirectoryIsloaded
          then
            ShowMessage ('No Image directory loaded')
          else
            begin
              if WarningExistDir
                then
                  SHowMessage('Make sure directory is empty to avoid messages') ;
              if SelectFilesDirectory.Execute
                then
                  begin
                    Savedirectory := SelectFilesDirectory.filename ;
                    with BootSectorInfo do
                      begin
                        imagename := '' ;
                        for bytecount := 1 to 24 do
                          begin
                            k := sname[bytecount] ;
                            if k > 0
                              then
                                imagename := imagename + chr(k) ;
                          end;
                        end ;
                    (* create logfile *)
                     logfilename := Savedirectory +  fileseparator + imagename + 'Logfile.txt' ;
                     AssignFile(LogFile, logfilename) ;
                     try
                       rewrite(logFile) ;
                     except
                       on E: EInOutError do
                         begin
                           ShowMessage('Error opening logfile' + E.Message) ;
                           exit ;
                         end ;
                      end ;
                      with BootSectorInfo do
                      begin
                         writeln(logfile,'DOS65 disc name = ' + imagename) ;
                         writeln(logfile,'Tracks = ' + IntTostr(smtrk)) ;
                         writeln(logfile,'Cylinders = ' + IntTostr(smcil)) ;
                         writeln(logfile,'Sectors per cylinder = ' + IntTostr(smsec)) ;
                         if (sboot.track > 0) or (sboot.sector > 0)
                           then
                             writeln(logfile,'Bootable, link = ' + IntTostr(sboot.track) + ' ' + IntTostr(sboot.sector))
                           else
                             writeln(logfile,'Not bootable') ;
                         writeln(logfile,'Double Sided Double Density 80 tracks 640K interleave factor 3') ;
                       end;
                    (* Show options used *)
                    if StripNonPrinting
                      then
                        writeln(logfile,'Non printing charaters (ESC sequence, FF) removed') ;
                    write(logfile, 'ASCII file conversion ') ;
                    case asciichoice of
                      CDOS65: writeln(logfile,'DOS65 (CR)') ;
                      CDOS  : writeln(logfile,'DOS/Windows (CR+LF)') ;
                      CUNIX : writeln(logfile,'UNIX (LF)') ;
                    end ;
                    (* create subdirs *)
                    for dircnt := 1 to 7 do
                      if IsDir[dircnt]
                        then
                          begin
                            subdirfilename := Savedirectory + fileseparator + chr(dircnt + ord('A') -1) ;
                            writeln(logfile,'Subdirectory ' + chr(dircnt + ord('A') -1) ) ;
                            if not DirectoryExists(subdirfilename)
                              then
                                if not CreateDir (subdirfilename)
                                  then
                                    ShowMessage('Error creating directory ' + subdirfilename) ;
                          end ;

                  end;

              (* dump all files *)

              if directorycount > 0
                then
                  for filecnt := 1 to directorycount do
                    begin
                                          if directory[filecnt].subdir = ''
                        then
                          savefilename := savedirectory + fileseparator  + directory[filecnt].filename
                        else
                          savefilename := savedirectory + fileseparator + directory[filecnt].subdir +  fileseparator + directory[filecnt].filename ;
                      if not SaveDOS65file(filecnt, Savefilename)
                        then
                          begin
                            ShowMessage('Save file ' + Savefilename + ' failed') ;
                            exit
                          end
                        else
                          with directory[filecnt] do
                            begin
                              (* build string with length, bgad, runad *)

                              infostring := IntToStr(filecnt) + ' ' ;
                              while length(infostring) < 4 do
                                infostring := ' ' + infostring ;

                              if subdir <> ''
                                then
                                  infostring := infostring + subdir + '/' ;
                              infostring := infostring + filename ;
                              while length(infostring) < 20 do
                                infostring := infostring + ' ' ;


                              with FirstTSL do
                                begin
                                  modestring := '     ' ;
                                  fmode := filemode and 3 ;
                                  case fmode of
                                    0 : modestring := ' DEFAULT' ;
                                    1 : modestring := ' ASCII  ' ;
                                    2 : modestring := ' BINARY ' ;
                                    3 : modestring := ' TOKEN  ' ;
                                  end;
                                  infostring := infostring + modestring +
                                                ' Size=' + IntToHex(flln,4) +' Beginaddr=' + IntToHex(stad,4) + ' Runadr=' + IntToHex(rnad,4) ;
                                end ;
                               writeln(logfile, infostring) ;

                            end;
                    end;
                closefile(logfile) ;
                Infomemo.lines.add('All files saved') ;
             end;
end ;



procedure TMainForm.MOpenImageClick(Sender: TObject);

var

  imagefilesize,
  bytecount : integer ;

begin

if OpenImage.Execute then
  begin
    if ImageFileIsOpen
      then
        begin
          CloseFile(Imagefile) ;
            mainform.caption := 'DOS Image manager ';
          Init ;
         end;
    Imagefilename := OpenImage.Filename;
    try
      AssignFile(ImageFile, Imagefilename) ;
      reset(ImageFile) ;
      ImageFileIsOpen := true ;
    except
      on E: EInOutError do
        begin
          ShowMessage ( 'Opening image ' + ExtractFileName(Imagefilename) + ' failed') ;
          ImageFileIsOpen := false ;
          Infomemo.Clear ;
        end;
    end ;

    if ImageFileIsOpen
      then
        begin
          (* change caption *)
          mainform.caption := 'DOS Image manager ' + ExtractFileName(ImageFilename)  ;
          (* read first sector *)
          for bytecount := 0 to sectorlength -1 do
          try
            Read(ImageFile, Firstsector[bytecount] ) ;
          except
            on E: EInOutError do
              begin
                ShowMessage ( 'Reading image file' + Imagefilename + ' failed') ;
                ImagefileIsOpen := false ;
              end ;
          end ;
        end ;

    if ImageFileIsOpen
      then
        begin
          Infomemo.Clear ;
          Infomemo.lines.add('Image file ' + imagefilename) ;

          (* Fill First sector data record *)
           with bootsectorinfo do
             begin
               for bytecount := 0 to 24 do
                 sname[bytecount] := Firstsector[bytecount + 63] ;
               smtrk := Firstsector[33] ;
               smcil := Firstsector[34] ;
               smsec := Firstsector[35] ;

               (* Boot TSA *)
               sboot.track := Firstsector[48] ;
               sboot.sector := Firstsector[49] ;

               for bytecount := 1 to 7 do
                 IsDir[bytecount] := false ;

               (* get TSA of directories A .. G *)
               Atsa.track  := FirstSector[50] ;
               Atsa.sector := FirstSector[51] ;
               Btsa.track  := FirstSector[52] ;
               Btsa.sector := FirstSector[53] ;
               Ctsa.track  := FirstSector[54] ;
               Ctsa.sector := FirstSector[55] ;
               Dtsa.track  := FirstSector[56] ;
               Dtsa.sector := FirstSector[57] ;
               Etsa.track  := FirstSector[58] ;
               Etsa.sector := FirstSector[59] ;
               Ftsa.track  := FirstSector[60] ;
               Ftsa.sector := FirstSector[61] ;
               Gtsa.track  := FirstSector[62] ;
               Gtsa.sector := FirstSector[63] ;


               (* test if this could be a supported image
                 allowed combinations are
                 SSDD40 single sided double density 40 tracks
                 SSDD80 single sided double density 80 tracks
                 DSDD80 double sided double density 40 tracks
                 smtrk   smcil smsec
                 40      16     16    SSDD40 160K
                 80      16     16    SSDD80 320K
                 80      32     16    DSDD80 640K    *)
               floppydisksize := 0 ;
               if (smtrk = 40) and (smcil = 16) and (smsec = 16)
                 then
                   floppydisksize := SSDD40
                 else  if (smtrk = 80) and (smcil = 16) and (smsec = 16)
                   then
                     floppydisksize := SSDD80
                 else  if (smtrk = 80) and (smcil = 32) and (smsec = 16)
                   then
                     floppydisksize := DSDD80 ;
               (* determine size of file *)
               imagefilesize := FileSize(imagefile) ;
               if (floppydisksize > 0 )
                 then
                   begin
                     if (imagefilesize = SSDD40) or
                        (imagefilesize = SSDD80) or
                        (imagefilesize = DSDD80)
                       then
                         floppydisksize := imagefilesize
                       else
                         floppydisksize := 0 ;
                   end ;
                if floppydisksize = 0
                  then
                    begin
                      ShowMessage( Imagefilename +  ' is not a valid image') ;
                      CloseFile(Imagefile) ;
                      ImageFileIsopen := false ;
                      Infomemo.Clear ;
                     end
                   else
                     begin
                       reset(imagefile) ;
                       for bytecount := 0  to imagefilesize - 1 do
                      try
                        Read(ImageFile, disk[bytecount] ) ;
                        except
                          on E: EInOutError do
                            begin
                              ShowMessage ( 'Reading image file' + Imagefilename + ' failed') ;
                             ImagefileIsOpen := false ;
                             CloseFile(imagefile)
                            end ;
                        end ;
                     end;


             end ;
        end   ;



  end;

end;

procedure TMainForm.SavenumberChange(Sender: TObject);
begin

end;

procedure TMainForm.SavenumberExit(Sender: TObject);

var
  Isnumber : boolean ;
  NrDirectoryEntry: integer ;

begin

  (* we get here with a click in Savenumber edit *)

  (* check if valid directory entry *)
  Isnumber := true ;
  try
    NrdirectoryEntry := StrToInt(Savenumber.text) ;
  except
    Isnumber := false ;
  end ;
  if Isnumber and (NrdirectoryEntry >0) and  (NrdirectoryEntry < directorycount + 1)
    then
      begin
        Isnumber := true ;
        (* get filename to save in *)
        Bnumber.visible := false ;
        savenumber.visible := false ;
        SelectSaveFile.filename := Directory[NrDirectoryEntry].filename ;
        if SelectSaveFile.execute
          then
            begin
              Savefilename := SelectSaveFile.filename ;
              if FileExists(Savefilename)
                then
                  if MessageDlg('Existing file', 'Do you wish to overwrite?',
                                mtConfirmation, [mbYes, mbNo, mbIgnore],0) = mrYes
                     then
                       DeleteFile(Savefilename) ;
               Infomemo.Lines.add('Saving file ' + Directory[NrDirectoryEntry].filename + ' as ' + Savefilename) ;
               if not SaveDOS65file(NrdirectoryEntry, Savefilename)
                 then
                   ShowMessage('Save file ' + Savefilename + ' failed') ;
            end ;
      end
    else
      begin
        ShowMessage('Invalid directory entry number') ;
      end ;
end;


procedure TMainForm.ShowDirectoryClick(Sender: TObject);

(* directory sector contains max 15 files
   14 bytes for name
    2 bytes for tsa
    empy file entry is 0
    if bit 7 first char = 1 then deleted file
    if more then one directory then byte 240 and 241 have tsa else 0
    for commands bit 7 can be set
    first directory sector is track 0 sector 3 (logical
    *)

var

  tsa, ntsa : Ttsa ;
  firstTSL : TFirstTSL ;

procedure AddToDirectory(subdir,filename: string ; tsa : Ttsa ) ;

begin

  directorycount := directorycount + 1;
  directory[directorycount].filename := filename ;
  directory[directorycount].subdir   := subdir ;
  directory[directorycount].tsa.track    := tsa.track ;
  directory[directorycount].tsa.sector   := tsa.sector ;
  directory[directorycount].firstTSL := firstTSL ;

end;

  procedure ListDirectory(subdir, filename: string ) ;

  var

    fmode: byte ;
    modestring,
    infostring : string ;


  begin

    (* build string with length, bgad, runad *)

    infostring := IntToStr(directorycount) + ' ' ;
    while length(infostring) < 4 do
      infostring := ' ' + infostring ;

    if subdir <> ''
      then
        infostring := infostring + subdir + '/' ;
    infostring := infostring + filename ;
    while length(infostring) < 20 do
      infostring := infostring + ' ' ;


    with FirstTSL do
      begin
        modestring := '     ' ;
        fmode := filemode and 3 ;
        case fmode of
          0 : modestring := ' DEF' ;
          1 : modestring := ' ASC' ;
          2 : modestring := ' BIN' ;
          3 : modestring := ' TOK' ;
        end;
        infostring := infostring + modestring +
                      ' Size=' + IntToHex(flln,4) +' Beginaddr=' + IntToHex(stad,4) + ' Runadr=' + IntToHex(rnad,4) ;
      end ;
    Infomemo.Lines.Add(infostring) ;

  end;

  procedure DirectorysectorAdd(tsa : Ttsa ; subdir : string ) ;

  var

   ch : byte ;
   cnt,
   dircnt : integer ;
   addressinfile : integer ;
   filename : string ;

   procedure GetFirstTSL (tsa : Ttsa);

     var
      tsladdressinfile : integer ;

     begin

     tsladdressinfile  := tsaPosInfile(tsa.track, SectorPhys(tsa.sector)) ;

     with Firsttsl do
       begin
         nextftsl.track  := disk[tsladdressinfile] ;
         nextftsl.sector := disk[tsladdressinfile + 1] ;
         filemode        := disk[tsladdressinfile + 4] ;
         stad            := disk[tsladdressinfile + $10]  + disk[tsladdressinfile + $11] * 256 ;
         rnad            := disk[tsladdressinfile + $12]  + disk[tsladdressinfile + $13] * 256 ;
         flln            := disk[tsladdressinfile + $14 ] + disk[tsladdressinfile + $15] * 256 ;
       end;

     end;

   begin

     addressinfile  := tsaPosInfile(tsa.track, SectorPhys(tsa.sector)) ;

     for dircnt := 1 to 15 do
       begin
         filename := '' ;
         ch := disk[addressinfile + (dircnt-1) * 16] ;
         (* no file or deleted file entry? *)
         if ((ch > 0) and (ch < 128))
           then
             begin
               for cnt := 0 to 13 do
                 begin
                   ch := disk[addressinfile + cnt + (dircnt -1) * 16] and 127 ;
                   (* only acceptable characters in filename *)
                   if ch > 0
                     then
                       begin
                         if not (chr(ch) in filecharset)
                           then
                             ch  := ord('-') ;
                         filename := filename + chr(ch) ;
                       end ;
                   end ;
               tsa.track  := disk[addressinfile + 14 + (dircnt -1) * 16] ;
               tsa.sector := disk[addressinfile + 15 + (dircnt -1) * 16] ;

               (* we have a file, now get the first tsl info of this file *)
               GetFirstTSL(tsa)  ;
               AddToDirectory(subdir, filename, tsa) ;
               ListDirectory(subdir, filename) ;

            end ;
         end ;

     (* more directory sectors ? *)
      ntsa.track  := disk[AddressInfile + 240] ;
      ntsa.sector := disk[AddressInfile + 241] ;

end;

procedure DirectoryAddSubdir(tsa : Ttsa ; subdir: char) ;

  begin

    if (tsa.track > 0) or (tsa.sector > 0)
      then
        begin
          Isdir[ord(subdir) - ord('A') + 1] := true  ;
          DirectorySectorAdd(tsa, subdir) ;
          while (ntsa.track + ntsa.sector) > 0 do
             DirectorySectorAdd(ntsa, subdir) ;
        end;
  end;

begin

  if not ImageFileIsOpen
    then
      begin
        ShowMessage('Image file not loaded') ;
        exit ;
      end;

  (* list directory, start at first sector *)
  directorycount := 0 ;
  Infomemo.Lines.Add('Directory of image '+ imagename) ;
  ntsa.track := 0 ;
  ntsa.sector := 0 ;
  tsa.track := 0 ;
  tsa.sector := 3 ;
  DirectorySectorAdd(tsa, '') ;

  (* anmymore? list them     *)

  while (ntsa.track + ntsa.sector) > 0 do
    DirectorySectorAdd(ntsa, '') ;

  with BootsectorInfo do
    begin
      (* handle subdirs *)
       DirectoryAddSubdir(Atsa,'A') ;
       DirectoryAddSubdir(Btsa,'B') ;
       DirectoryAddSubdir(Ctsa,'C') ;
       DirectoryAddSubdir(Dtsa,'D') ;
       DirectoryAddSubdir(Etsa,'E') ;
       DirectoryAddSubdir(Ftsa,'F') ;
       DirectoryAddSubdir(Gtsa,'G') ;
     end ;
  DirectoryIsLoaded := true ;
end;

end.

