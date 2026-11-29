unit fGMV_RPCError;  //kt //codex 11/29/26

// Formerly fROR_PCall. Checks Vitals RPC replies and displays server errors.

{
================================================================================
*
*       Package:        ROR - Clinical Case Registries
*       Date Created:   $Revision: 1 $  $Modtime: 4/19/05 11:40a $
*       Site:           Hines OIFO
*       Developers:     Sergey.Gavrilov@med.va.gov
*
*       Description:    RPC call and RPC Error Window
*
*       Notes:
*
================================================================================
*       $Archive: /Vitals/Vitals GUI  v 5.0.2.1 -5.0.3.1 - Patch GMVR-5-7 (CASMed, No CCOW) - Delphi 6/ROR/fROR_PCall.pas $
*
* $History: fROR_PCall.pas $
 * 
 * *****************  Version 1  *****************
 * User: Vhaishandria Date: 5/24/05    Time: 3:32p
 * Created in $/Vitals/Vitals GUI  v 5.0.2.1 -5.0.3.1 - Patch GMVR-5-7 (CASMed, No CCOW) - Delphi 6/ROR
 * 
 * *****************  Version 3  *****************
 * User: Vhaishandria Date: 11/12/04   Time: 5:41p
 * Updated in $/CP Modernization/ROR
 * 
 * *****************  Version 2  *****************
 * User: Vhaishandria Date: 10/19/04   Time: 5:48p
 * Updated in $/CP Modernization/ROR
 * 
 * *****************  Version 1  *****************
 * User: Vhaishandria Date: 9/02/04    Time: 1:17p
 * Created in $/CP Modernization/ROR
 * 
 * *****************  Version 7  *****************
 * User: Vhaishgavris Date: 8/06/04    Time: 4:09p
 * Updated in $/CCR v1.0/Current
 *
 * *****************  Version 6  *****************
 * User: Vhaishgavris Date: 8/02/04    Time: 12:59p
 * Updated in $/CCR v1.0/Current
 *
 * *****************  Version 5  *****************
 * User: Vhaishgavris Date: 3/26/04    Time: 3:48p
 * Updated in $/ICR v3.0/Current
*
================================================================================
}
interface

uses
  System.UITypes, SysUtils, Classes, Forms, Dialogs, StdCtrls;  //kt //codex 11/29/26

type

  TRPCMode = set of (

    rpcSilent,          // Do not show any error messages
                        // (only return the error codes)

    rpcNoResChk,        // Do not check the Results array for the errors  //kt //codex 11/28/26
                        // returned by the remote procedure. This flag must be
                        // used for the remote procedures that do not conform
                        // to the error reporting format supported by the
                        // CheckRPCError function.

    rpcReturnTransportError  // Include Broker exception rows in the caller's reply.  //kt //codex 11/28/26
  );

  TRPCErrorForm = class(TForm)
    Msg: TMemo;
    btnOk: TButton;
    procedure btnOkClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

function  CheckRPCError( RPCName: String; Results: TStrings;
            RPCMode: TRPCMode = [] ): Integer;

implementation

uses
  uGMV_Common

  ;
{$R *.DFM}

function CheckRPCError(RPCName: String; Results: TStrings;
           RPCMode: TRPCMode = [] ): Integer;
var
  i, n: Integer;
  buf, rc: String;
  form: TRPCErrorForm;
begin
  if Results.Count = 0 then
    begin
      Result := mrOK;
      buf := 'The ''' + RPCName + ''' remote procedure returned nothing!';
      if Not (rpcSilent in RPCMode) then
        MessageDialog('RPC Error', buf, mtError, [mbOK], mrOK, 0);
      Results.Add('-1001^1');
      Results.Add('-1001^' + buf);
      Exit;
    end;

  Result := 0;
  rc := Piece(Results[0], '^');

  if StrToIntDef(rc, 0) < 0 then
    begin
      Result := mrOK;
      if Not (rpcSilent in RPCMode) then
        begin
          form := TRPCErrorForm.Create(Application);
          n := StrToIntDef(Piece(Results[0], '^', 2), 0);
          with form.Msg.Lines do
            begin
              buf := 'The error code ''' + rc + ''' was returned by the '''
                + RPCName + ''' remote procedure!';
              if n > 0 then
                begin
                  buf := buf + ' The problem had been caused by the following ';
                  if n > 1 then
                    buf := buf + 'errors (in reverse chronological order):'
                  else
                    buf := buf + 'error: ';
                  Add(buf);
                  for i := 1 to n do
                    begin
                      buf := Results[i];
                      Add('');  Add(' ' + Piece(buf,'^',2));
                      Add(' Error Code: ' + Piece(buf,'^',1) + ';' + #9 +
                        'Place: ' + StringReplace(Piece(buf,'^',3),'~','^',[]));
                    end;
                end
              else
                Add(buf);
            end;
          Result := form.ShowModal;
          form.Free;
        end;
    end;

end;
////////////////////////////////////////////////////////////////////////////////

procedure TRPCErrorForm.btnOkClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

end.
