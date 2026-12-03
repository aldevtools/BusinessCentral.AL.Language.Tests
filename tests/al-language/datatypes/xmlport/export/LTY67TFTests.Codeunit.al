// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 93547, xmlports 93548, codeunit 93549 (writer Y67, gap cycle 6 follow-up)
// Probe: a TableFilter field of a table (the field of the Permission Import Export shape: Tenant Permission."Security Filter") in a field element of an
//   Xml xmlport and a VariableText xmlport, export and import: a filter set by Evaluate, no filter, a filter on a text field with an or; the same
//   field read with Format at format 0 and 9; Evaluate into a TableFilter FIELD from the table-qualified text, a text that names another table,
//   an unqualified text, an empty text, a text with two fields, and Evaluate into a Variant holding the field value.
//   The RecordRef route (TableFilterField_SetFromText) is pinned by records/W4PlatformAndMeta.al:272-340; Evaluate with the Security Filter of
//   Tenant Permission by permissions/lt-y48-security-filter/Y48ExpandedSecurityFilter.al:104,209.
// BC versions: 27, 28, 29

table 93547 "LT Y67 TF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Filt; TableFilter) { }
        field(3; Note; Text[100]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

xmlport 93548 "LT Y67 TF Export"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(R; "LT Y67 TF Row")
            {
                MinOccurs = Zero;
                fieldelement(Id; R.Id) { }
                fieldelement(Filter; R.Filt) { MinOccurs = Zero; }
                fieldelement(Note; R.Note) { MinOccurs = Zero; }
            }
        }
    }
}

codeunit 93549 "LT Y67 TF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y67 TF Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Evaluate(Row.Filt, 'LT Y67 TF Row: Id=2..5');
        Row.Note := 'range';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Note := 'none';
        Row.Insert();
        Row.Init();
        Row.Id := 3;
        Evaluate(Row.Filt, 'LT Y67 TF Row: Note=a|b');
        Row.Note := 'quote';
        Row.Insert();
    end;

    local procedure ExportText(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"LT Y67 TF Export", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
        exit(Result);
    end;

    local procedure Back(Id: Integer): Text
    var
        Row: Record "LT Y67 TF Row";
    begin
        if not Row.Get(Id) then
            exit('missing');
        exit('[' + Format(Row.Filt) + ']|[' + Format(Row.Filt, 0, 9) + ']');
    end;

    [Test]
    procedure TableFilterField_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('xml', ExportText());
        Observer.Observe('row1 format', Back(1));
        Observer.Observe('row2 format', Back(2));
        Observer.Observe('row3 format', Back(3));
        Observer.Expect('xml', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|  <R>|    <Id>1</Id>|    <Filter>LT Y67 TF Row: Id=2..5</Filter>|    <Note>range</Note>|  </R>|  <R>|    <Id>2</Id>|    <Filter />|    <Note>none</Note>|  </R>|  <R>|    <Id>3</Id>|    <Filter>LT Y67 TF Row: Note=a|b</Filter>|    <Note>quote</Note>|  </R>|</Root>|');
        Observer.Expect('row1 format', '[LT Y67 TF Row: Id=2..5]|[LT Y67 TF Row: Id=2..5]');
        Observer.Expect('row2 format', '[]|[]');
        Observer.Expect('row3 format', '[LT Y67 TF Row: Note=a|b]|[LT Y67 TF Row: Note=a|b]');
        Observer.Verify();
    end;
}
