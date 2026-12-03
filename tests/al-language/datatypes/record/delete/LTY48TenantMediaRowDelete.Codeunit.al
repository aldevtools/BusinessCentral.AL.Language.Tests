// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-system-tables
// Scope: in-scope (Tenant Media and Tenant Media Set are Scope = Cloud)
// Fixtures used: Probe Observer (69160); Base App table "Document Attachment" (1173) and its ImportAttachment (the four-argument
//        Media.ImportStream with a file name compiles only inside Microsoft's apps, as in Y44MediaExportStream.al); self-contained objects 92926 - 92928
// Probe: gap cycle 5, spec G5-04 (writer Y48). The Tenant Media row of a media imported with a file name; Delete, Modify (Content cleared,
//        Description changed) and Insert of Tenant Media rows from AL code, and what the Media field that holds the id then shows;
//        the Tenant Media Set rows of a MediaSet import and a Delete of the Tenant Media row of a set item.
//        Every write runs in a codeunit of its own (Codeunit.Run): an error BC raises is observed and the test goes on (the containers
//        refuse writes inside a TryFunction). Media ids are GUIDs and are never printed: relations only.
//        Asserted values: the CI containers BC 27.5, 28.5 and 29.0, all the same. A SaaS sandbox BC 29 gave the same rows but its license refuses
//        every write to Tenant Media and Tenant Media Set (ClientInsertDenied and so on), so the write values come from the containers only.
// Writer Y57 (corpus issue 996), TM_RowOfOwnImports, TM_RowOfFourArgImport_MoreNames: AL's own two- and three-argument ImportStream
//        writes Description (the second argument), Mime Type (the third, or application/octet-stream) and NO File Name; Document
//        Attachment's four-argument import derives the Mime Type from the extension (.json application/json, .TXT text/plain, .csv
//        text/csv, .xml text/xml) and refuses .xlsx/.docx text content (MediaUnsupportedFormat). Measured: SaaS sandbox BC 29 and the
//        Linux CI containers BC 27.5, 28.5, 29.0; image/png on a text stream differs on Linux 29.0 and is held in
//        Suspect_TM_RowOfOwnImport_ImageMimeOnText (not a test) for the Windows check.
// BC versions: 27, 28, 29

codeunit 56828 "LT Y48 Tenant Media Row Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        LastGuid: Guid;

    // Error texts can carry a media id or a session id: both change per run.
    local procedure ScrubIds(Value: Text): Text
    begin
        Value := Between(Value, 'ID=''', '''');
        Value := Between(Value, 'session ID: ''', '''');
        exit(Value);
    end;

    local procedure Between(Value: Text; StartText: Text; EndText: Text): Text
    var
        StartPos: Integer;
        Rest: Text;
        EndPos: Integer;
    begin
        StartPos := StrPos(Value, StartText);
        if StartPos = 0 then
            exit(Value);
        Rest := CopyStr(Value, StartPos + StrLen(StartText));
        EndPos := StrPos(Rest, EndText);
        if EndPos = 0 then
            exit(Value);
        exit(CopyStr(Value, 1, StartPos + StrLen(StartText) - 1) + 'x' + CopyStr(Rest, EndPos));
    end;

    local procedure Run(Name: Text; Step: Text; Arg: Text; RowId: Integer; MediaGuid: Guid)
    var
        StepCu: Codeunit "LT Y48 TM Step";
    begin
        StepCu.SetStep(Step, Arg, RowId, MediaGuid);
        ClearLastError();
        if StepCu.Run() then
            Observer.Observe(Name, 'ok:' + StepCu.GetResult())
        else
            Observer.Observe(Name, 'error:' + ScrubIds(GetLastErrorText()) + '|' + GetLastErrorCode());
        LastGuid := StepCu.GetMediaGuid();
    end;

    // The Tenant Media Set row of one item (Media Index is a time-based number and the key order follows the media ids: neither is printed).
    local procedure SetItem(SetId: Guid; ItemId: Guid): Text
    var
        TMS: Record "Tenant Media Set";
    begin
        TMS.SetRange(ID, SetId);
        if TMS.FindSet() then
            repeat
                if TMS."Media ID".MediaId() = ItemId then
                    exit('row: company=' + Format(TMS."Company Name" = CompanyName()) + ' hasvalue=' + Format(TMS."Media ID".HasValue()) + ' index>0=' + Format(TMS."Media Index" > 0) + ';');
            until TMS.Next() = 0;
        exit('no row;');
    end;

    local procedure TmRow(Id: Guid): Text
    var
        TM: Record "Tenant Media";
        Company: Text;
    begin
        if not TM.Get(Id) then
            exit('no row');
        TM.CalcFields(Content);
        if TM."Company Name" = CompanyName() then
            Company := '<CompanyName()>'
        else
            Company := '[' + TM."Company Name" + ']';
        exit('Description=' + TM.Description + '|Mime Type=' + TM."Mime Type" + '|File Name=' + TM."File Name" + '|Height=' + Format(TM.Height) +
            '|Width=' + Format(TM.Width) + '|Company Name=' + Company + '|Prohibit Cache=' + Format(TM."Prohibit Cache") +
            '|Creating User empty=' + Format(TM."Creating User" = '') + '|Expiration empty=' + Format(TM."Expiration Date" = 0DT) +
            '|Security Token empty=' + Format(TM."Security Token" = '') + '|len=' + Format(TM.Content.Length()));
    end;

    [TryFunction]
    local procedure TryExportRow(var Row: Record "LT Y48 TM Row"; var TempBlob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Row.Pic.ExportStream(OutS);
    end;

    [TryFunction]
    local procedure TryExportDA(var DA: Record "Document Attachment"; var TempBlob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        DA."Document Reference ID".ExportStream(OutS);
    end;

    local procedure Exported(Ok: Boolean; var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        T: Text;
    begin
        if not Ok then
            exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.ReadText(T);
        exit('ok len=' + Format(TempBlob.Length()) + ' text=' + T);
    end;

    local procedure Export(var Row: Record "LT Y48 TM Row"): Text
    var
        TempBlob: Codeunit "Temp Blob";
    begin
        ClearLastError();
        exit(Exported(TryExportRow(Row, TempBlob), TempBlob));
    end;

    local procedure ExportDA(var DA: Record "Document Attachment"): Text
    var
        TempBlob: Codeunit "Temp Blob";
    begin
        ClearLastError();
        exit(Exported(TryExportDA(DA, TempBlob), TempBlob));
    end;

    local procedure DAMedia(No: Code[20]; var DA: Record "Document Attachment")
    begin
        DA.SetRange("Table ID", Database::"Document Attachment");
        DA.SetRange("No.", No);
        DA.FindFirst();
    end;

    [Test]
    procedure TM_DeleteRowOfHeldMedia()
    var
        DA: Record "Document Attachment";
        Row: Record "LT Y48 TM Row";
        Id: Guid;
        NullGuid: Guid;
    begin
        Clear(Observer);
        Run('attach', 'attach', 'TestFile_A.txt', 11, NullGuid);
        Id := LastGuid;
        Run('tm delete', 'tm delete', '', 0, Id);
        Observer.Observe('tm row after delete', TmRow(Id));
        DAMedia('LTY48TM11', DA);
        Observer.Observe('attachment: hasvalue', Format(DA."Document Reference ID".HasValue()));
        Observer.Observe('attachment: mediaid = id', Format(DA."Document Reference ID".MediaId() = Id));
        Observer.Observe('attachment: export', ExportDA(DA));

        Run('own import', 'own import', 'd', 12, NullGuid);
        Id := LastGuid;
        Run('own tm delete', 'tm delete', '', 0, Id);
        Observer.Observe('own tm row after delete', TmRow(Id));
        Row.Get(12);
        Observer.Observe('own: hasvalue', Format(Row.Pic.HasValue()));
        Observer.Observe('own: mediaid = id', Format(Row.Pic.MediaId() = Id));
        Observer.Observe('own: export', Export(Row));
        Observer.Expect('attach', 'ok:attached');
        Observer.Expect('tm delete', 'ok:Yes');
        Observer.Expect('tm row after delete', 'no row');
        Observer.Expect('attachment: hasvalue', 'No');
        Observer.Expect('attachment: mediaid = id', 'Yes');
        Observer.Expect('attachment: export', 'ok len=0 text=');
        Observer.Expect('own import', 'ok:imported');
        Observer.Expect('own tm delete', 'ok:Yes');
        Observer.Expect('own tm row after delete', 'no row');
        Observer.Expect('own: hasvalue', 'No');
        Observer.Expect('own: mediaid = id', 'Yes');
        Observer.Expect('own: export', 'ok len=0 text=');
        Observer.Verify();
    end;

    [Test]
    procedure TM_DeleteRowOfMediaInSet()
    var
        Row: Record "LT Y48 TM Row";
        TMS: Record "Tenant Media Set";
        SetId: Guid;
        Item1: Guid;
        Rows: Text;
        NullGuid: Guid;
    begin
        Clear(Observer);
        Run('import set', 'own import set', '', 51, NullGuid);
        SetId := LastGuid;
        Row.Get(51);
        Item1 := Row.Pics.Item(1);
        Run('tm delete item 1', 'tm delete', '', 0, Item1);
        Row.Get(51);
        Observer.Observe('pics count', Format(Row.Pics.Count()));
        if Row.Pics.Count() >= 1 then
            Observer.Observe('pics item 1 = deleted id', Format(Row.Pics.Item(1) = Item1));
        TMS.SetRange(ID, SetId);
        Observer.Observe('tms count', Format(TMS.Count()));
        Rows := SetItem(SetId, Item1);
        if Row.Pics.Count() >= 2 then
            Rows += SetItem(SetId, Row.Pics.Item(2));
        Observer.Observe('tms rows', Rows);
        Observer.Expect('import set', 'ok:imported');
        Observer.Expect('tm delete item 1', 'ok:Yes');
        Observer.Expect('pics count', '2');
        Observer.Expect('pics item 1 = deleted id', 'Yes');
        Observer.Expect('tms count', '2');
        Observer.Expect('tms rows', 'row: company=Yes hasvalue=No index>0=Yes;row: company=Yes hasvalue=Yes index>0=Yes;');
        Observer.Verify();
    end;
}
