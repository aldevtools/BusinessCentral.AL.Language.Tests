// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 File.Rename Copy GetStamp SetStamp Exists Erase
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
codeunit 61268 "LT P110 File Ops"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ErrHead(T: Text): Text
    var
        P1: Integer;
        P2: Integer;
        Cut: Integer;
    begin
        P1 := StrPos(T, '/');
        P2 := StrPos(T, '''');
        Cut := P1;
        if (Cut = 0) or ((P2 > 0) and (P2 < Cut)) then
            Cut := P2;
        if Cut > 0 then
            exit(CopyStr(T, 1, Cut - 1));
        exit(CopyStr(T, 1, 200));
    end;

    local procedure TempName(): Text
    begin
        exit(TemporaryPath() + DelChr(Format(CreateGuid()), '=', '{}-') + '.tmp');
    end;

    local procedure Cleanup(Name: Text)
    begin
        if File.Exists(Name) then
            File.Erase(Name);
    end;

    local procedure MakeFile(P: Text; Content: Text)
    var
        F: File;
    begin
        F.Create(P);
        F.TextMode(true);
        F.Write(Content);
        F.Close();
    end;

    local procedure LenOf(P: Text): Integer
    var
        F: File;
        L: Integer;
    begin
        F.Open(P);
        L := F.Len();
        F.Close();
        exit(L);
    end;

    [Test]
    procedure P110_Rename()
    var
        Observer: Codeunit "Probe Observer";
        A: Text;
        B: Text;
    begin
        A := TempName();
        B := TempName();
        MakeFile(A, 'content');
        Observer.Observe('rename', Format(File.Rename(A, B)));
        Observer.Observe('exists_old', Format(File.Exists(A)));
        Observer.Observe('exists_new', Format(File.Exists(B)));
        Observer.Observe('len_new', Format(LenOf(B)));
        Cleanup(A);
        Cleanup(B);
        Observer.Expect('rename', 'Yes');
        Observer.Expect('exists_old', 'No');
        Observer.Expect('exists_new', 'Yes');
        Observer.Expect('len_new', '9');
        Observer.Verify();
    end;

    [Test]
    procedure P110_RenameOntoExisting()
    var
        Observer: Codeunit "Probe Observer";
        A: Text;
        B: Text;
        TryOk: Boolean;
    begin
        A := TempName();
        B := TempName();
        MakeFile(A, 'aaaa');
        MakeFile(B, 'bb');
        TryOk := TryRename(A, B);
        Observer.Observe('rename_onto_existing_ok', Format(TryOk));
        if not TryOk then
            Observer.Observe('rename_onto_existing_error', ErrHead(GetLastErrorText()) + ' code=' + GetLastErrorCode());
        Observer.Observe('exists_a', Format(File.Exists(A)));
        Observer.Observe('len_b', Format(LenOf(B)));
        Cleanup(A);
        Cleanup(B);
        Observer.Expect('rename_onto_existing_ok', 'No');
        Observer.Expect('rename_onto_existing_error', 'The file  code=StreamIO:IO');
        Observer.Expect('exists_a', 'Yes');
        Observer.Expect('len_b', '4');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRename(A: Text; B: Text)
    begin
        File.Rename(A, B);
    end;
}
