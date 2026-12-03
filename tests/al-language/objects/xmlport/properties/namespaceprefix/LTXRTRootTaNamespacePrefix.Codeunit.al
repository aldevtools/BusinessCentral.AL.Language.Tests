// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table "LT Y68 XP Parent" (93656) and log codeunit "LT Y68 XP Log" (93661) from Y68XmlPortShapes.al;
//   own xmlports 75062-75068, test codeunit 75070
// local object: the schemas of the ports are what is under test
// Probe (observe only): al-runner issue 7396. An xmlport (Format = Xml) whose whole schema is one table element at the root with no child
//   elements: with a namespace prefix (the reported shape), plain, with a default namespace, with MaxOccurs = Once, with MinOccurs = Zero,
//   with table triggers that log, and with one field attribute as the only content (control). Export with 0, 1 and 2 rows in the table,
//   with a record filtered to one row handed to Xmlport.Export, and import of a document that is one empty root element.
//   Each observation is the return value and the exact exported text (lines joined with |), or the error text and code.
// BC versions: 27, 28, 29

codeunit 57188 "LT XRT Root Ta NamespacePrefix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT Y68 XP Log";

    local procedure Clean()
    var
        P: Record "LT Y68 XP Parent";
    begin
        P.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    local procedure Seed(Rows: Integer)
    var
        P: Record "LT Y68 XP Parent";
        Index: Integer;
    begin
        Clean();
        for Index := 1 to Rows do begin
            P.Init();
            P."No." := 'P' + Format(Index);
            P.Name := 'name ' + Format(Index);
            P.Insert();
        end;
    end;

    local procedure ReadLines(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryExport(XmlportId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Ok := Xmlport.Export(XmlportId, OutS);
        Result := 'returned ' + Format(Ok) + ': ' + ReadLines(TempBlob);
    end;

    [TryFunction]
    local procedure TryExportFiltered(XmlportId: Integer; No: Code[10]; var Result: Text)
    var
        P: Record "LT Y68 XP Parent";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        P.Get(No);
        P.SetRecFilter();
        TempBlob.CreateOutStream(OutS);
        Ok := Xmlport.Export(XmlportId, OutS, P);
        Result := 'returned ' + Format(Ok) + ': ' + ReadLines(TempBlob);
    end;

    local procedure Rows() Result: Text
    var
        P: Record "LT Y68 XP Parent";
    begin
        if P.FindSet() then
            repeat
                Result += '[' + P."No." + '|' + P.Name + ']';
            until P.Next() = 0;
    end;

    local procedure ObserveExport(var Observer: Codeunit "Probe Observer"; Name: Text; XmlportId: Integer; RowCount: Integer)
    var
        Result: Text;
    begin
        Seed(RowCount);
        if TryExport(XmlportId, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    local procedure ObserveExportFiltered(var Observer: Codeunit "Probe Observer"; Name: Text; XmlportId: Integer)
    var
        Result: Text;
    begin
        Seed(2);
        if TryExportFiltered(XmlportId, 'P2', Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
    end;

    local procedure ObserveAllExports(var Observer: Codeunit "Probe Observer"; XmlportId: Integer)
    begin
        ObserveExport(Observer, '0 rows', XmlportId, 0);
        ObserveExport(Observer, '1 row', XmlportId, 1);
        ObserveExport(Observer, '2 rows', XmlportId, 2);
        ObserveExportFiltered(Observer, 'record filtered to P2 of 2 rows', XmlportId);
    end;

    [Test]
    procedure RootTableNoChildren_NamespacePrefix_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveAllExports(Observer, Xmlport::"LT XRT Prefix");
        Observer.Expect('0 rows', 'returned Yes: <?xml version="1.0" encoding="UTF-8" standalone="no"?>|<v1:MyRequest xmlns:v1="http://example.com/v1" />|');
        Observer.Expect('1 row', 'returned Yes: <?xml version="1.0" encoding="UTF-8" standalone="no"?>|<v1:MyRequest xmlns:v1="http://example.com/v1" />|');
        Observer.Expect('2 rows', 'returned Yes: <?xml version="1.0" encoding="UTF-8" standalone="no"?>|<v1:MyRequest xmlns:v1="http://example.com/v1" />|<v1:MyRequest xmlns:v1="http://example.com/v1" />|');
        Observer.Expect('record filtered to P2 of 2 rows', 'returned Yes: <?xml version="1.0" encoding="UTF-8" standalone="no"?>|<v1:MyRequest xmlns:v1="http://example.com/v1" />|');
        Observer.Verify();
    end;
}
