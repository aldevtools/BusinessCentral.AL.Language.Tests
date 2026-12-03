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

codeunit 56829 "LT Y48 Tenant Media Row Insert"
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

    [Test]
    procedure TM_InsertByCode_ThenUseAsMediaId()
    var
        Row: Record "LT Y48 TM Row";
        NewId: Guid;
        NewId2: Guid;
    begin
        Clear(Observer);
        NewId := CreateGuid();
        Run('insert', 'tm insert', 'company', 0, NewId);
        Observer.Observe('tm row', TmRow(NewId));
        Run('set pic by recref', 'set pic by recref', '', 31, NewId);
        Row.Get(31);
        Observer.Observe('pic: hasvalue', Format(Row.Pic.HasValue()));
        Observer.Observe('pic: mediaid = new id', Format(Row.Pic.MediaId() = NewId));
        Observer.Observe('pic: export', Export(Row));

        NewId2 := CreateGuid();
        Run('insert without company', 'tm insert', '', 0, NewId2);
        Observer.Observe('tm row without company', TmRow(NewId2));
        Run('set pic by recref without company', 'set pic by recref', '', 32, NewId2);
        Row.Get(32);
        Observer.Observe('pic without company: hasvalue', Format(Row.Pic.HasValue()));
        Observer.Observe('pic without company: export', Export(Row));

        Run('insert same id again', 'tm insert', 'company', 0, NewId);
        Observer.Expect('insert', 'ok:Yes');
        Observer.Expect('tm row', 'Description=|Mime Type=|File Name=|Height=0|Width=0|Company Name=<CompanyName()>|Prohibit Cache=No|Creating User empty=Yes|Expiration empty=Yes|Security Token empty=Yes|len=1');
        Observer.Expect('set pic by recref', 'ok:Yes');
        Observer.Expect('pic: hasvalue', 'Yes');
        Observer.Expect('pic: mediaid = new id', 'Yes');
        Observer.Expect('pic: export', 'ok len=1 text=1');
        Observer.Expect('insert without company', 'ok:Yes');
        Observer.Expect('tm row without company', 'Description=|Mime Type=|File Name=|Height=0|Width=0|Company Name=[]|Prohibit Cache=No|Creating User empty=Yes|Expiration empty=Yes|Security Token empty=Yes|len=1');
        Observer.Expect('set pic by recref without company', 'ok:Yes');
        Observer.Expect('pic without company: hasvalue', 'Yes');
        Observer.Expect('pic without company: export', 'ok len=1 text=1');
        Observer.Expect('insert same id again', 'ok:No');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_TenantMediaDescriptionOnly_ReadsBack()
    var
        TenantMedia: Record "Tenant Media";
        Id: Guid;
    begin
        Initialize();
        Id := ProbeId();
        TenantMedia.Init();
        TenantMedia.ID := Id;
        TenantMedia.Description := 'Synthetic description';
        TenantMedia.Insert(false);
        Clear(TenantMedia);
        TenantMedia.Get(Id);
        TenantMedia.TestField(Description, 'Synthetic description');
        TenantMedia.Delete();
    end;
    local procedure Initialize()
    var
        TenantMedia: Record "Tenant Media";
    begin
        TenantMedia.SetRange(ID, ProbeId());
        TenantMedia.DeleteAll();
    end;

    local procedure ProbeId(): Guid
    begin
        exit('eb5700b7-a069-42c4-a86e-404e2839defc');
    end;
}
