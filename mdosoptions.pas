unit mdosoptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TFOptions }

  TFOptions = class(TForm)
    BCExit: TButton;
    CKWarningExistdir: TCheckBox;
    CkStripnonPrinting: TCheckBox;
    RBDOS65: TRadioButton;
    RBDOS: TRadioButton;
    RBUnix: TRadioButton;
    procedure BCExitClick(Sender: TObject);
    procedure CkStripnonPrintingChange(Sender: TObject);
    procedure CKWarningExistdirChange(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure RBDOS65Change(Sender: TObject);
    procedure RBDOSChange(Sender: TObject);
    procedure RBUnixChange(Sender: TObject);
    procedure ToggleBox1Change(Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

type
  Tconvchoice = (CDOS65, CDOS, CUNIX) ;

var
  FOptions: TFOptions;
  asciichoice : Tconvchoice ;
  StripNonPrinting : boolean ;
  WarningExistDir : boolean ;


implementation

{$R *.lfm}

{ TFOptions }

procedure TFOptions.BCExitClick(Sender: TObject);
begin
  Close ;
end;



procedure TFOptions.CkStripnonPrintingChange(Sender: TObject);
begin
  StripNonPrinting := CKStripNonprinting.checked ;
end;

procedure TFOptions.CKWarningExistdirChange(Sender: TObject);
begin
  WarningExistDir :=  CKWarningExistdir.checked ;
end;

procedure TFOptions.Edit1Change(Sender: TObject);
begin

  asciichoice := CDOS65 ;

end;

procedure TFOptions.FormCreate(Sender: TObject);
begin

  CKStripnonprinting.checked := StripNonPrinting ;
  CKWarningExistdir.checked := WarningExistDir ;

  if asciichoice = CDOS65
    then
      begin
        RBDOS65.checked := true ;
        RBDOS.checked := false ;
        RBUnix.checked := false ;
      end
  else if asciichoice = CDOS
    then
      begin
  RBDOS65.checked := false ;
        RBDOS.checked := true ;
        RBUnix.checked := false ;
      end
   else if asciichoice = CUNIX
     then
       begin
         RBDOS65.checked := false ;
         RBDOS.checked := false ;
         RBUnix.checked := true ;
      end ;

end;

procedure TFOptions.RBDOS65Change(Sender: TObject);
begin
  asciichoice := CDOS65 ;
end;

procedure TFOptions.RBDOSChange(Sender: TObject);
begin
  asciichoice := CDOS ;

end;


procedure TFOptions.RBUnixChange(Sender: TObject);
begin
    asciichoice := CUnix ;

end;

procedure TFOptions.ToggleBox1Change(Sender: TObject);
begin

end;

end.

