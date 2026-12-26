// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-getrecord-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: none. Objects only, no tests: what the LookupLeftRow*.al files share.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: the record that Page.RunModal and Page.GetRecord hand back when the row of the page changed while the page was open.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

table 76391 "LR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Code[10]) { }
        field(4; Kind; Code[10]) { }
        field(5; Num; Integer) { InitValue = 7; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 76632 "LR Data"
{
    // Zero or one row 'A'. The caller's record then holds other values than the stored row in every field but Code.
    procedure PrepareOne(var Row: Record "LR Row"; var R: Record "LR Row"; State: Text)
    begin
        Row.DeleteAll();
        if State <> 'Empty' then begin
            Row."Code" := 'A';
            Row.Name := 'stored';
            Row.Grp := 'C';
            Row.Kind := 'K';
            Row.Num := 3;
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
        if Row."Code" = '' then
            Row."Code" := 'PRE';
        Row.Name := 'caller';
        Row.Grp := 'Z';
        Row.Kind := 'Z';
        Row.Num := 5;
        R := Row;
    end;

    // One to three rows A, B, C, named by State: the number is the row count and the letter the row the caller starts on.
    procedure PrepareRows(var Row: Record "LR Row"; var R: Record "LR Row"; State: Text)
    begin
        Row.DeleteAll();
        Add('A');
        if not State.Contains('1') then
            Add('B');
        if State.Contains('3') then
            Add('C');
        Commit();
        Clear(Row);
        Row.Get(Target(State));
        Row.Name := 'caller';
        Row.Kind := 'Z';
        Row.Num := 5;
        R := Row;
    end;

    local procedure Add(RowCode: Code[10])
    var
        Row: Record "LR Row";
    begin
        Row."Code" := RowCode;
        Row.Name := 'stored' + RowCode;
        Row.Grp := 'C';
        Row.Kind := 'K';
        Row.Num := 3;
        Row.Insert();
    end;

    local procedure Target(State: Text): Code[10]
    begin
        if State.EndsWith('B') then
            exit('B');
        if State.EndsWith('C') then
            exit('C');
        exit('A');
    end;

    // State Del*: deletes the row. State Mod*: moves it out of the filter on Grp.
    procedure Change(State: Text)
    var
        Other: Record "LR Row";
    begin
        if State = 'Empty' then
            exit;
        Other.Get(Target(State));
        if State.StartsWith('Del') then
            Other.Delete()
        else begin
            Other.Grp := 'X';
            Other.Modify();
        end;
    end;

    procedure Show(R: Record "LR Row"): Text
    begin
        exit(R."Code" + '/' + R.Name + '/' + R.Grp + '/' + R.Kind + '/' + Format(R.Num));
    end;
}
