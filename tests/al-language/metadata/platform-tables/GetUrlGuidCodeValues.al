// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-clienttype-string-objecttype-integer-recordref-boolean-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 83650 to 83658 and test codeunit 83661
// Probe: al-runner issue 6924 (a partner suite), follow-up of GetUrlGuidKeyBookmark.al. Measured on BC 27.5, 28.5 and 29.0; every value below is identical on the three.
// Facts: the bookmark= value of GetUrl(Client, 'My Company', ObjectType::Page, 21, RecordRef [, UseFilters]) for a primary key of a Guid and a Code field (Guid first, Code first),
//   the Code field of the length 10, 20, 50 and 250, the Guid {01020304-0506-0708-090A-0B0C0D0E0F10} and the null Guid, and 16 Code values: the empty Code, A, A1, a1,
//   A-1, 'A 1', ' A', 'A ', A&B, A=B, A+B, A/B, A%B, a value with an umlaut, A;B and a value of the full length of the field; ClientType::Web, Windows and Default, and the
//   forms 5 arguments, UseFilters false and true. A typed Record gets three Code values and the full length value for the Guid {01020304-...}. Each result is shown after
//   the base address of the same client type ('<base>'), with %20 written as <sp>.
// Results: a Code next to a Guid is written like a Code in any other key: after the Guid bytes (Guid first) or before them (Code first); with Code first each Code character takes two bytes (A is 41 00) and two zero bytes end the Code
//   before the Guid bytes (the exact text is in the values). The Code is in upper case (a1 gives the bookmark of A1) and without leading and trailing spaces (' A' and 'A ' give the bookmark of A); a space inside
//   and the characters & = + / % ; and an umlaut are written as the bytes of the characters, not as text; the length of the Code field is part of the key header and not of the
//   value. Web, Windows and Default give the same bookmark, the 5 argument form and UseFilters false give the same text and UseFilters true gives no bookmark; a typed
//   Record gives the same text as the RecordRef.
// The blocker it settles: a partner suite with a Guid and a Code key (Windows with both orders, Code[10] on Windows, longer and other Code values).
// BC versions: 27, 28, 29

table 83650 "GUV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 83651 "GUV GC10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83655 "GUV CG10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

table 83652 "GUV GC20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83656 "GUV CG20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

table 83653 "GUV GC50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[50]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83657 "GUV CG50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[50]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

table 83654 "GUV GC250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; "Code"; Code[250]) { }
    }

    keys
    {
        key(PK; Id, "Code") { Clustered = true; }
    }
}

table 83658 "GUV CG250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[250]) { }
        field(2; Id; Guid) { }
    }

    keys
    {
        key(PK; "Code", Id) { Clustered = true; }
    }
}

codeunit 83661 "GUV GetUrl Guid Code"
{
    Subtype = Test;
    TestPermissions = Disabled;


    var
        Observer: Codeunit "Probe Observer";
        Part: Integer;
        OnlyForm: Integer;

    local procedure Obs(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
    end;


    local procedure Rel(Url: Text; Base: Text): Text
    begin
        if Url = '' then
            exit('<empty>');
        if Base.EndsWith('/') then
            Base := CopyStr(Base, 1, StrLen(Base) - 1);
        if Url.StartsWith(Base) then
            Url := '<base>' + CopyStr(Url, StrLen(Base) + 1);
        exit(Url.Replace('%20', '<sp>'));
    end;

    [TryFunction]
    local procedure TryRef(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, RecRef, true);
        end;
    end;

    [TryFunction]
    local procedure TryRow(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUV Row"; var R: Text)
    begin
        case Form of
            1:
                R := GetUrl(Client, 'My Company', OT, Id, Row);
            2:
                R := GetUrl(Client, 'My Company', OT, Id, Row, false);
            3:
                R := GetUrl(Client, 'My Company', OT, Id, Row, true);
        end;
    end;

    local procedure RefUrl(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRef(Form, Client, OT, Id, RecRef, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure RowUrl(Form: Integer; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUV Row"): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryRow(Form, Client, OT, Id, Row, R) then
            exit('ok|' + Rel(R, GetUrl(Client)));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure InPart(State: Text): Boolean
    begin
        if Part = 0 then
            exit(true);
        case State of
            'stored', 'notstored', 'temp', 'opentemp':
                exit(Part = 1);
            'filtpk', 'filtname', 'marked':
                exit(Part = 2);
        end;
        exit(Part = 3);
    end;

    local procedure AllForms(State: Text; Client: ClientType; OT: ObjectType; Id: Integer; var RecRef: RecordRef)
    begin
        if not InPart(State) then
            exit;
        if (OnlyForm = 0) or (OnlyForm = 1) then
            Obs(State + ' 5', RefUrl(1, Client, OT, Id, RecRef));
        if (OnlyForm = 0) or (OnlyForm = 2) then
            Obs(State + ' false', RefUrl(2, Client, OT, Id, RecRef));
        if (OnlyForm = 0) or (OnlyForm = 3) then
            Obs(State + ' true', RefUrl(3, Client, OT, Id, RecRef));
    end;

    local procedure AllRowForms(State: Text; Client: ClientType; OT: ObjectType; Id: Integer; var Row: Record "GUV Row")
    begin
        if not InPart(State) then
            exit;
        Obs(State + ' 5', RowUrl(1, Client, OT, Id, Row));
        Obs(State + ' false', RowUrl(2, Client, OT, Id, Row));
        Obs(State + ' true', RowUrl(3, Client, OT, Id, Row));
    end;

    local procedure Seed()
    var
        Row: Record "GUV Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'A1';
        Row.Name := 'x';
        Row.Insert();
        Row.Init();
        Row."No." := 'B2';
        Row.Name := 'y';
        Row.Insert();
    end;

    local procedure RunRef(Client: ClientType; OT: ObjectType; Id: Integer; PartNo: Integer)
    var
        Row: Record "GUV Row";
        Tmp: Record "GUV Row" temporary;
        RecRef: RecordRef;
    begin
        Seed();
        Part := PartNo;
        Row.Get('A1');
        RecRef.GetTable(Row);
        AllForms('stored', Client, OT, Id, RecRef);
        Clear(Row);
        Row."No." := 'N1';
        RecRef.GetTable(Row);
        AllForms('notstored', Client, OT, Id, RecRef);
        Tmp."No." := 'T1';
        Tmp.Insert();
        RecRef.GetTable(Tmp);
        AllForms('temp', Client, OT, Id, RecRef);
        Clear(RecRef);
        RecRef.Open(83650, true);
        RecRef.Field(1).Value := 'T2';
        RecRef.Insert();
        AllForms('opentemp', Client, OT, Id, RecRef);
        Clear(RecRef);
        Row.Reset();
        Row.SetRange("No.", 'A1');
        Row.FindFirst();
        RecRef.GetTable(Row);
        AllForms('filtpk', Client, OT, Id, RecRef);
        Row.Reset();
        Row.SetRange(Name, 'x');
        Row.FindFirst();
        RecRef.GetTable(Row);
        AllForms('filtname', Client, OT, Id, RecRef);
        Row.Reset();
        Row.Get('A1');
        RecRef.GetTable(Row);
        RecRef.Mark(true);
        AllForms('marked', Client, OT, Id, RecRef);
        RecRef.MarkedOnly(true);
        AllForms('markedonly', Client, OT, Id, RecRef);
        Clear(RecRef);
        Row.Reset();
        Row.Get('A1');
        RecRef.GetTable(Row);
        RecRef.MarkedOnly(true);
        AllForms('markedonly nomarks', Client, OT, Id, RecRef);
        Seed();
    end;

    local procedure RunRec(Client: ClientType; OT: ObjectType; Id: Integer; PartNo: Integer)
    var
        Row: Record "GUV Row";
        Tmp: Record "GUV Row" temporary;
    begin
        Seed();
        Part := PartNo;
        Row.Get('A1');
        AllRowForms('stored', Client, OT, Id, Row);
        Clear(Row);
        Row."No." := 'N1';
        AllRowForms('notstored', Client, OT, Id, Row);
        Tmp."No." := 'T1';
        Tmp.Insert();
        AllRowForms('temp', Client, OT, Id, Tmp);
        Row.Reset();
        Row.SetRange("No.", 'A1');
        Row.FindFirst();
        AllRowForms('filtpk', Client, OT, Id, Row);
        Row.Reset();
        Row.SetRange(Name, 'x');
        Row.FindFirst();
        AllRowForms('filtname', Client, OT, Id, Row);
        Row.Reset();
        Row.Get('A1');
        Row.Mark(true);
        AllRowForms('marked', Client, OT, Id, Row);
        Row.MarkedOnly(true);
        AllRowForms('markedonly', Client, OT, Id, Row);
        Seed();
    end;

    local procedure RunGC10(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV GC10";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full10', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full10', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_GC10_C1()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C2()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C3()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 3);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C4()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C5()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C6()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 6);
        Observer.Expect('g1 full10 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('g1 full10 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('g1 full10 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C7()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 7);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C8()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 8);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C9()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 9);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C10()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 10);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC10_C11()
    begin
        Clear(Observer);
        RunGC10(ClientType::Web, 11);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null full10 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('null full10 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('null full10 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C1()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C2()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C3()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C4()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C5()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C6()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 6);
        Observer.Expect('g1 full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('g1 full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('g1 full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C7()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C8()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C9()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C10()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC10_C11()
    begin
        Clear(Observer);
        RunGC10(ClientType::Windows, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('null full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('null full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C1()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C2()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C3()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C4()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C5()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C6()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 6);
        Observer.Expect('g1 full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('g1 full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('g1 full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C7()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C8()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C9()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C10()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC10_C11()
    begin
        Clear(Observer);
        RunGC10(ClientType::Default, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('null full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bw0YBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Expect('null full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunCG10(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV CG10";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full10', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full10', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_CG10_C1()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bx0YBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bx0YBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C2()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C3()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 3);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C4()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C5()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C6()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 6);
        Observer.Expect('g1 full10 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 full10 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 full10 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bx0YBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bx0YBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C7()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 7);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C8()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 8);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C9()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 9);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C10()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 10);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG10_C11()
    begin
        Clear(Observer);
        RunCG10(ClientType::Web, 11);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null full10 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Expect('null full10 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Expect('null full10 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C1()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C2()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C3()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C4()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C5()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C6()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 6);
        Observer.Expect('g1 full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C7()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C8()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C9()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C10()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG10_C11()
    begin
        Clear(Observer);
        RunCG10(ClientType::Windows, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Expect('null full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Expect('null full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C1()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C2()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C3()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C4()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C5()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C6()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 6);
        Observer.Expect('g1 full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bx0YBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C7()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C8()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bx0YBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C9()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C10()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bx0YBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG10_C11()
    begin
        Clear(Observer);
        RunCG10(ClientType::Default, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bx0YBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full10 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Expect('null full10 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=49%3bx0YBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Expect('null full10 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunGC20(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV GC20";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full20', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full20', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_GC20_C1()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C2()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C3()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 3);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C4()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C5()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C6()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 6);
        Observer.Expect('g1 full20 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full20 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full20 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C7()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 7);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C8()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 8);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C9()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 9);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C10()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 10);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC20_C11()
    begin
        Clear(Observer);
        RunGC20(ClientType::Web, 11);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null full20 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full20 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full20 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C1()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C2()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C3()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C4()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C5()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C6()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 6);
        Observer.Expect('g1 full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C7()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C8()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C9()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C10()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC20_C11()
    begin
        Clear(Observer);
        RunGC20(ClientType::Windows, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C1()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C2()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C3()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C4()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C5()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C6()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 6);
        Observer.Expect('g1 full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C7()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C8()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C9()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C10()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC20_C11()
    begin
        Clear(Observer);
        RunGC20(ClientType::Default, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3bxEYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunCG20(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV CG20";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full20', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full20', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_CG20_C1()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byEYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byEYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C2()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C3()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 3);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C4()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C5()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C6()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 6);
        Observer.Expect('g1 full20 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full20 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full20 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byEYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byEYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C7()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 7);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C8()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 8);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C9()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 9);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C10()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 10);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG20_C11()
    begin
        Clear(Observer);
        RunCG20(ClientType::Web, 11);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null full20 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full20 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full20 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C1()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C2()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C3()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C4()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C5()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C6()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 6);
        Observer.Expect('g1 full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C7()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C8()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C9()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C10()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG20_C11()
    begin
        Clear(Observer);
        RunCG20(ClientType::Windows, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C1()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C2()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C3()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C4()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C5()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C6()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 6);
        Observer.Expect('g1 full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byEYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C7()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C8()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byEYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C9()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C10()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byEYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG20_C11()
    begin
        Clear(Observer);
        RunCG20(ClientType::Default, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byEYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full20 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full20 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=69%3byEYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full20 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunGC50(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV GC50";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full50', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full50', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_GC50_C1()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C2()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C3()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 3);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C4()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C5()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C6()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 6);
        Observer.Expect('g1 full50 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full50 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full50 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C7()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 7);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C8()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 8);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C9()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 9);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C10()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 10);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC50_C11()
    begin
        Clear(Observer);
        RunGC50(ClientType::Web, 11);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null full50 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full50 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full50 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C1()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C2()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C3()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C4()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C5()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C6()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 6);
        Observer.Expect('g1 full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C7()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C8()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C9()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C10()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC50_C11()
    begin
        Clear(Observer);
        RunGC50(ClientType::Windows, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C1()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C2()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C3()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C4()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C5()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C6()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 6);
        Observer.Expect('g1 full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('g1 full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C7()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C8()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C9()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C10()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC50_C11()
    begin
        Clear(Observer);
        RunGC50(ClientType::Default, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3bxUYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWg%3d%3d');
        Observer.Expect('null full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunCG50(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV CG50";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full50', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full50', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_CG50_C1()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byUYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byUYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C2()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C3()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 3);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C4()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C5()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C6()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 6);
        Observer.Expect('g1 full50 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full50 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full50 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byUYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3byUYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C7()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 7);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C8()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 8);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C9()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 9);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C10()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 10);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG50_C11()
    begin
        Clear(Observer);
        RunCG50(ClientType::Web, 11);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Expect('null full50 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full50 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full50 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C1()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C2()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C3()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C4()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C5()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C6()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 6);
        Observer.Expect('g1 full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C7()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C8()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C9()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C10()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG50_C11()
    begin
        Clear(Observer);
        RunCG50(ClientType::Windows, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C1()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C2()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 2);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C3()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 3);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C4()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 4);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C5()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 5);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C6()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 6);
        Observer.Expect('g1 full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3byUYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C7()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 7);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C8()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 8);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3byUYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C9()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 9);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C10()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 10);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3byUYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG50_C11()
    begin
        Clear(Observer);
        RunCG50(ClientType::Default, 11);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3byUYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Expect('null full50 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full50 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=129%3byUYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgAAAACR');
        Observer.Expect('null full50 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunGC250(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV GC250";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 12 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 13 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 14 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 15 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 16 then begin
            OnlyForm := 1;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 17 then begin
            OnlyForm := 2;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 18 then begin
            OnlyForm := 3;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 19 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 20 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 21 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 22 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 23 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 24 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 25 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 26 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 27 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 28 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 29 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 30 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 31 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 32 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 33 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 34 then begin
            OnlyForm := 1;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 35 then begin
            OnlyForm := 2;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 36 then begin
            OnlyForm := 3;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full250', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_GC250_C1()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C2()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 2);
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C3()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 3);
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C4()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 4);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C5()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 5);
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C6()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 6);
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C7()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 7);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C8()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 8);
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C9()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 9);
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C10()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 10);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C11()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 11);
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C12()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 12);
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C13()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 13);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C14()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 14);
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C15()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 15);
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C16()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 16);
        Observer.Expect('g1 full250 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C17()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 17);
        Observer.Expect('g1 full250 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C18()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 18);
        Observer.Expect('g1 full250 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C19()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 19);
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C20()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 20);
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C21()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 21);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C22()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 22);
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C23()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 23);
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C24()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 24);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C25()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 25);
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C26()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 26);
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C27()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 27);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C28()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 28);
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C29()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 29);
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C30()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 30);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C31()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 31);
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C32()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 32);
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C33()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 33);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C34()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 34);
        Observer.Expect('null full250 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C35()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 35);
        Observer.Expect('null full250 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_GC250_C36()
    begin
        Clear(Observer);
        RunGC250(ClientType::Web, 36);
        Observer.Expect('null full250 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C1()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C2()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 2);
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C3()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 3);
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C4()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 4);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C5()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 5);
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C6()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 6);
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C7()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 7);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C8()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 8);
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C9()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 9);
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C10()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 10);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C11()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 11);
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C12()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 12);
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C13()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 13);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C14()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 14);
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C15()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 15);
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C16()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 16);
        Observer.Expect('g1 full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C17()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 17);
        Observer.Expect('g1 full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C18()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 18);
        Observer.Expect('g1 full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C19()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 19);
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C20()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 20);
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C21()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 21);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C22()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 22);
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C23()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 23);
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C24()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 24);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C25()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 25);
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C26()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 26);
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C27()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 27);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C28()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 28);
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C29()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 29);
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C30()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 30);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C31()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 31);
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C32()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 32);
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C33()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 33);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C34()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 34);
        Observer.Expect('null full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C35()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 35);
        Observer.Expect('null full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_GC250_C36()
    begin
        Clear(Observer);
        RunGC250(ClientType::Windows, 36);
        Observer.Expect('null full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C1()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C2()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 2);
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C3()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 3);
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C4()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 4);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C5()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 5);
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALQAx');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C6()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 6);
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAIAAx');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C7()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 7);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C8()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 8);
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0E%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C9()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 9);
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJgBC');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C10()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 10);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAPQBC');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C11()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 11);
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAKwBC');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C12()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 12);
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EALwBC');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C13()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 13);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAJQBC');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C14()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 14);
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C15()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 15);
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f0EAOwBC');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C16()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 16);
        Observer.Expect('g1 full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C17()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 17);
        Observer.Expect('g1 full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRBAMCAQYFCAcJCgsMDQ4PEAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C18()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 18);
        Observer.Expect('g1 full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C19()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 19);
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C20()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 20);
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C21()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 21);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C22()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 22);
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAMQ%3d%3d');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C23()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 23);
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALQAx');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C24()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 24);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAIAAx');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C25()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 25);
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C26()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 26);
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0E%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C27()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 27);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJgBC');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C28()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 28);
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAPQBC');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C29()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 29);
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAKwBC');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C30()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 30);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EALwBC');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C31()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 31);
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAJQBC');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C32()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 32);
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f8QAMQ%3d%3d');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C33()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 33);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f0EAOwBC');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C34()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 34);
        Observer.Expect('null full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C35()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 35);
        Observer.Expect('null full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bxkYBAACRAAAAAAAAAAAAAAAAAAAAAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFo%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_GC250_C36()
    begin
        Clear(Observer);
        RunGC250(ClientType::Default, 36);
        Observer.Expect('null full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    local procedure RunCG250(Client: ClientType; Chunk: Integer)
    var
        Row: Record "GUV CG250";
        RecRef: RecordRef;
        G: Guid;
    begin
        if Chunk = 1 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('g1 ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 2 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('g1 A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 3 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('g1 A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 4 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('g1 a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 5 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('g1 A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 6 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('g1 A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 7 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('g1  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 8 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('g1 A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 9 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('g1 A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 10 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('g1 A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 11 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('g1 A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 12 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('g1 A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 13 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('g1 A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 14 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('g1 Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 15 then begin
            OnlyForm := 0;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('g1 A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 16 then begin
            OnlyForm := 1;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 17 then begin
            OnlyForm := 2;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 18 then begin
            OnlyForm := 3;
            Evaluate(G, '{01020304-0506-0708-090A-0B0C0D0E0F10}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('g1 full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 19 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := '';
            RecRef.GetTable(Row);
            AllForms('null ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 20 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A';
            RecRef.GetTable(Row);
            AllForms('null A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 21 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A1';
            RecRef.GetTable(Row);
            AllForms('null A1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 22 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'a1';
            RecRef.GetTable(Row);
            AllForms('null a1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 23 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A-1';
            RecRef.GetTable(Row);
            AllForms('null A-1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 24 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A 1';
            RecRef.GetTable(Row);
            AllForms('null A 1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 25 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := ' A';
            RecRef.GetTable(Row);
            AllForms('null  A', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 26 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A ';
            RecRef.GetTable(Row);
            AllForms('null A ', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 27 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A&B';
            RecRef.GetTable(Row);
            AllForms('null A&B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 28 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A=B';
            RecRef.GetTable(Row);
            AllForms('null A=B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 29 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A+B';
            RecRef.GetTable(Row);
            AllForms('null A+B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 30 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A/B';
            RecRef.GetTable(Row);
            AllForms('null A/B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 31 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A%B';
            RecRef.GetTable(Row);
            AllForms('null A%B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 32 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'Ä1';
            RecRef.GetTable(Row);
            AllForms('null Ä1', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 33 then begin
            OnlyForm := 0;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'A;B';
            RecRef.GetTable(Row);
            AllForms('null A;B', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 34 then begin
            OnlyForm := 1;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 35 then begin
            OnlyForm := 2;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full250', Client, ObjectType::Page, 21, RecRef);
        end;
        if Chunk = 36 then begin
            OnlyForm := 3;
            Evaluate(G, '{00000000-0000-0000-0000-000000000000}');
            Clear(Row);
            Row.Id := G;
            Row."Code" := 'ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ';
            RecRef.GetTable(Row);
            AllForms('null full250', Client, ObjectType::Page, 21, RecRef);
        end;
    end;

    [Test]
    procedure Web_CG250_C1()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 1);
        Observer.Expect('g1  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bykYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bykYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C2()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 2);
        Observer.Expect('g1 A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C3()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 3);
        Observer.Expect('g1 A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C4()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 4);
        Observer.Expect('g1 a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C5()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 5);
        Observer.Expect('g1 A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C6()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 6);
        Observer.Expect('g1 A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C7()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 7);
        Observer.Expect('g1  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C8()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 8);
        Observer.Expect('g1 A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C9()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 9);
        Observer.Expect('g1 A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C10()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 10);
        Observer.Expect('g1 A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C11()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 11);
        Observer.Expect('g1 A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C12()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 12);
        Observer.Expect('g1 A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C13()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 13);
        Observer.Expect('g1 A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C14()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 14);
        Observer.Expect('g1 Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C15()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 15);
        Observer.Expect('g1 A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C16()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 16);
        Observer.Expect('g1 full250 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C17()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 17);
        Observer.Expect('g1 full250 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C18()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 18);
        Observer.Expect('g1 full250 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C19()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 19);
        Observer.Expect('null  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bykYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=29%3bykYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C20()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 20);
        Observer.Expect('null A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C21()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 21);
        Observer.Expect('null A1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C22()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 22);
        Observer.Expect('null a1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C23()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 23);
        Observer.Expect('null A-1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C24()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 24);
        Observer.Expect('null A 1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C25()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 25);
        Observer.Expect('null  A 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C26()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 26);
        Observer.Expect('null A  5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C27()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 27);
        Observer.Expect('null A&B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C28()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 28);
        Observer.Expect('null A=B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C29()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 29);
        Observer.Expect('null A+B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C30()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 30);
        Observer.Expect('null A/B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C31()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 31);
        Observer.Expect('null A%B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C32()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 32);
        Observer.Expect('null Ä1 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C33()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 33);
        Observer.Expect('null A;B 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C34()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 34);
        Observer.Expect('null full250 5', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C35()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 35);
        Observer.Expect('null full250 false', 'ok|<base>/?company=My<sp>Company&page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Web_CG250_C36()
    begin
        Clear(Observer);
        RunCG250(ClientType::Web, 36);
        Observer.Expect('null full250 true', 'ok|<base>/?company=My<sp>Company&page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C1()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C2()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 2);
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C3()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 3);
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C4()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 4);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C5()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 5);
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C6()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 6);
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C7()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 7);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C8()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 8);
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C9()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 9);
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C10()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 10);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C11()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 11);
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C12()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 12);
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C13()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 13);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C14()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 14);
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C15()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 15);
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C16()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 16);
        Observer.Expect('g1 full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C17()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 17);
        Observer.Expect('g1 full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C18()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 18);
        Observer.Expect('g1 full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C19()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 19);
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C20()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 20);
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C21()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 21);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C22()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 22);
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C23()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 23);
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C24()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 24);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C25()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 25);
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C26()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 26);
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C27()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 27);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C28()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 28);
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C29()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 29);
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C30()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 30);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C31()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 31);
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C32()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 32);
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C33()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 33);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C34()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 34);
        Observer.Expect('null full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C35()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 35);
        Observer.Expect('null full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_CG250_C36()
    begin
        Clear(Observer);
        RunCG250(ClientType::Windows, 36);
        Observer.Expect('null full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C1()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 1);
        Observer.Expect('g1  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C2()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 2);
        Observer.Expect('g1 A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C3()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 3);
        Observer.Expect('g1 A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C4()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 4);
        Observer.Expect('g1 a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C5()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 5);
        Observer.Expect('g1 A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C6()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 6);
        Observer.Expect('g1 A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C7()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 7);
        Observer.Expect('g1  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C8()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 8);
        Observer.Expect('g1 A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Expect('g1 A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C9()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 9);
        Observer.Expect('g1 A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C10()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 10);
        Observer.Expect('g1 A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C11()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 11);
        Observer.Expect('g1 A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C12()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 12);
        Observer.Expect('g1 A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C13()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 13);
        Observer.Expect('g1 A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C14()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 14);
        Observer.Expect('g1 Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACRBAMCAQYFCAcJCgsMDQ4PEA%3d%3d');
        Observer.Expect('g1 Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C15()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 15);
        Observer.Expect('g1 A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJEEAwIBBgUIBwkKCwwNDg8Q');
        Observer.Expect('g1 A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C16()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 16);
        Observer.Expect('g1 full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C17()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 17);
        Observer.Expect('g1 full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQQDAgEGBQgHCQoLDA0ODxA%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C18()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 18);
        Observer.Expect('g1 full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C19()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 19);
        Observer.Expect('null  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=29%3bykYBAAJ7AAAAAJE%3d');
        Observer.Expect('null  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C20()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 20);
        Observer.Expect('null A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C21()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 21);
        Observer.Expect('null A1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null A1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C22()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 22);
        Observer.Expect('null a1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f0EAMQAAAACR');
        Observer.Expect('null a1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C23()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 23);
        Observer.Expect('null A-1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALQAxAAAAAJE%3d');
        Observer.Expect('null A-1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C24()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 24);
        Observer.Expect('null A 1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAIAAxAAAAAJE%3d');
        Observer.Expect('null A 1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C25()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 25);
        Observer.Expect('null  A 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null  A true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C26()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 26);
        Observer.Expect('null A  5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=31%3bykYBAAJ7%2f0EAAAAAkQ%3d%3d');
        Observer.Expect('null A  true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C27()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 27);
        Observer.Expect('null A&B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJgBCAAAAAJE%3d');
        Observer.Expect('null A&B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C28()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 28);
        Observer.Expect('null A=B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAPQBCAAAAAJE%3d');
        Observer.Expect('null A=B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C29()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 29);
        Observer.Expect('null A+B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAKwBCAAAAAJE%3d');
        Observer.Expect('null A+B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C30()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 30);
        Observer.Expect('null A/B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EALwBCAAAAAJE%3d');
        Observer.Expect('null A/B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C31()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 31);
        Observer.Expect('null A%B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAJQBCAAAAAJE%3d');
        Observer.Expect('null A%B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C32()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 32);
        Observer.Expect('null Ä1 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=33%3bykYBAAJ7%2f8QAMQAAAACR');
        Observer.Expect('null Ä1 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C33()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 33);
        Observer.Expect('null A;B 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=35%3bykYBAAJ7%2f0EAOwBCAAAAAJE%3d');
        Observer.Expect('null A;B true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C34()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 34);
        Observer.Expect('null full250 5', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C35()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 35);
        Observer.Expect('null full250 false', 'ok|<base>My<sp>Company/runpage?page=21&bookmark=529%3bykYBAAJ7%2f1oAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAWgBaAFoAAAAAkQ%3d%3d');
        Observer.Verify();
    end;

    [Test]
    procedure Default_CG250_C36()
    begin
        Clear(Observer);
        RunCG250(ClientType::Default, 36);
        Observer.Expect('null full250 true', 'ok|<base>My<sp>Company/runpage?page=21');
        Observer.Verify();
    end;

}
