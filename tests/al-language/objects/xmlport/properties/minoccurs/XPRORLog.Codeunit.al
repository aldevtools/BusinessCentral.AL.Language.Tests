// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-minoccurs-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; table 75193 "XP ROZ Party" and xmlport
//   75195 "XP ROZ Fields" of XpRootTableOnceZeroExport.al; own xmlports 75720-75724, codeunits 75725-75726.
// local object: the row loop of a root table element with MaxOccurs = Once, MinOccurs = Zero, driven by the export triggers.
// Probe: al-runner issue 6924, review of the export of that root (XpRootTableOnceZeroExport.al pins an empty OnAfterGetRecord and one
//   assignment, with one, no and two rows). This file measures what that pin does not, on the same Fields port shape (four field
//   elements) with a log of the trigger calls (SingleInstance codeunit "XP ROR Log"):
//   - no OnAfterGetRecord (0, 1, 2, 3 rows), an empty one (3 rows);
//   - Skip, Break and Quit in OnAfterGetRecord, on the first, second and third row (1, 2, 3 rows);
//   - the record key read in OnPostXmlPort, with and without OnAfterGetRecord (0 to 3 rows);
//   - the number of OnAfterGetRecord calls (the log of each export).
//   - a first OnAfterGetRecord that writes the table or moves the record (port XP ROR Write, ROR_Write_*): Name assigned without Modify, Modify
//     of a non-key field, another variable that modifies or deletes the second row, Delete of the current row, Get of the third row, Next, a SetRange of City in the body that excludes the second row, SetCurrentKey(Name) with Ascending(false).
//   Each test records, per row count, whether Xmlport.Export raised, the error, the exported text (lines joined with |) and the trigger
//   log (agr:<key> for each OnAfterGetRecord call, post:<key> for OnPostXmlPort).
// Facts (BC 27.5, 28.5 and 29.0 gave the same values):
//   - The export holds the first row, whatever the row count; with the filter that selects no row it is the XML declaration alone.
//     Without an OnAfterGetRecord the text is the same as with an empty or a logging one.
//   - OnAfterGetRecord runs once for each export (log agr:C1), also with two and three rows; without the trigger nothing is logged.
//   - OnPostXmlPort sees the record that was read last: no row blank, one row C1, two or three rows C2 (the second row is read ahead).
//     This is the same with and without OnAfterGetRecord.
//   - Skip in the first OnAfterGetRecord: the declaration alone for 1, 2 and 3 rows; OnPostXmlPort sees C1 (one row) or C2.
//     Break: the declaration alone; OnPostXmlPort sees C1 for 1, 2 and 3 rows. Quit: the declaration alone, Xmlport.Export returns
//     without error, OnPostXmlPort does not run.
//   - Skip, Break or Quit at the second or third row never fires (OnAfterGetRecord runs for the first row only): the first row is
//     exported and OnPostXmlPort sees C2.
//   - A write in the first OnAfterGetRecord (BC 27.5, 28.5 and 29.0 gave the same values; the export is not inside a TryFunction): the exported row is the record as the body left it
//     (Name := 'X' without Modify exports X; Modify of City exports and stores Changed; Delete of the current row still exports it; Get('C3')
//     or Next() exports C3 or C2). The row OnPostXmlPort sees is read after the body, as the next row after the position the record holds
//     then, from the table as the body left it: another variable's Modify of row 2 shows (post:C2:Other2); a Delete of row 2 gives
//     C3 for three rows and leaves C1 for two; a Delete of the current row gives C2 for two and three rows and keeps C1 for one row;
//     Get('C3') gives post:C3 (no row after it), Next() (record on C2) gives post:C3. The log of the body itself is `agr:C1:<Name>`, one call.
// BC versions: 27.5, 28.5, 29.0

codeunit 75725 "XP ROR Log"
{
    // local object: trigger log and the key at which the ports skip, break or quit.
    SingleInstance = true;

    var
        Lines: Text;
        StopKey: Code[20];
        Mode: Integer;

    procedure Reset(NewStopKey: Code[20]; NewMode: Integer)
    begin
        Lines := '';
        StopKey := NewStopKey;
        Mode := NewMode;
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure Add(Line: Text)
    begin
        if Lines <> '' then
            Lines += '|';
        Lines += Line;
    end;

    procedure GetLines(): Text
    begin
        exit(Lines);
    end;

    procedure GetStopKey(): Code[20]
    begin
        exit(StopKey);
    end;
}

xmlport 75720 "XP ROR No Trigger"
{
    // local object: no OnAfterGetRecord.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }
        }
    }

    trigger OnPostXmlPort()
    begin
        Log.Add('post:' + Party."No.");
    end;

    var
        Log: Codeunit "XP ROR Log";
}

xmlport 75721 "XP ROR Logging Trigger"
{
    // local object: OnAfterGetRecord that only logs.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('agr:' + Party."No.");
            end;
        }
    }

    trigger OnPostXmlPort()
    begin
        Log.Add('post:' + Party."No.");
    end;

    var
        Log: Codeunit "XP ROR Log";
}

xmlport 75722 "XP ROR Skip"
{
    // local object: OnAfterGetRecord skips at the stop key.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('agr:' + Party."No.");
                if Party."No." = Log.GetStopKey() then
                    currXMLport.Skip();
            end;
        }
    }

    trigger OnPostXmlPort()
    begin
        Log.Add('post:' + Party."No.");
    end;

    var
        Log: Codeunit "XP ROR Log";
}

xmlport 75723 "XP ROR Break"
{
    // local object: OnAfterGetRecord breaks at the stop key.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('agr:' + Party."No.");
                if Party."No." = Log.GetStopKey() then
                    currXMLport.Break();
            end;
        }
    }

    trigger OnPostXmlPort()
    begin
        Log.Add('post:' + Party."No.");
    end;

    var
        Log: Codeunit "XP ROR Log";
}

xmlport 75724 "XP ROR Quit"
{
    // local object: OnAfterGetRecord quits at the stop key.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('agr:' + Party."No.");
                if Party."No." = Log.GetStopKey() then
                    currXMLport.Quit();
            end;
        }
    }

    trigger OnPostXmlPort()
    begin
        Log.Add('post:' + Party."No.");
    end;

    var
        Log: Codeunit "XP ROR Log";
}

xmlport 75727 "XP ROR Write"
{
    // local object: OnAfterGetRecord writes the table or moves the record, by the mode of the log codeunit.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }

            trigger OnAfterGetRecord()
            var
                Other: Record "XP ROZ Party";
            begin
                Log.Add('agr:' + Party."No." + ':' + Party.Name);
                case Log.GetMode() of
                    1:
                        Party.Name := 'X';
                    2:
                        begin
                            Party.City := 'Changed';
                            Party.Modify();
                        end;
                    3:
                        begin
                            Other.Get('C2');
                            Other.Name := 'Other2';
                            Other.Modify();
                        end;
                    4:
                        Party.Delete();
                    5:
                        begin
                            Other.Get('C2');
                            Other.Delete();
                        end;
                    6:
                        Party.Get('C3');
                    7:
                        Party.Next();
                    8:
                        Party.SetRange(City, 'Paris');
                    9:
                        begin
                            Party.SetCurrentKey(Name);
                            Party.Ascending(false);
                        end;
                end;
                Log.Add('end:' + Party."No." + ':' + Party.Name);
            end;
        }
    }

    trigger OnPostXmlPort()
    begin
        Log.Add('post:' + Party."No." + ':' + Party.Name);
    end;

    var
        Log: Codeunit "XP ROR Log";
}

codeunit 75726 "XP ROR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XP ROR Log";

    local procedure SeedParties()
    var
        Party: Record "XP ROZ Party";
    begin
        Party.DeleteAll();
        AddParty('C1', 'First & Co', 'Gent', 'BE');
        AddParty('C2', 'Second', '', 'DE');
        AddParty('C3', 'Third', 'Paris', 'FR');
    end;

    local procedure AddParty(No: Code[20]; Name: Text[100]; City: Text[30]; Country: Code[10])
    var
        Party: Record "XP ROZ Party";
    begin
        Party."No." := No;
        Party.Name := Name;
        Party.City := City;
        Party."Country Code" := Country;
        Party.Insert();
    end;

    [TryFunction]
    local procedure TryExport(PortId: Integer; var Party: Record "XP ROZ Party"; var Data: Text)
    begin
        ExportData(PortId, Party, Data);
    end;

    local procedure ExportData(PortId: Integer; var Party: Record "XP ROZ Party"; var Data: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Part: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(PortId, OutS, Party);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Data <> '' then
                Data += '|';
            Data += Part;
        end;
    end;

    // Rows = how many parties the export gets: 0 none, 1 C1, 2 C1 and C2, 3 all.
    local procedure ObserveRows(PortId: Integer; Rows: Integer; StopKey: Code[20])
    begin
        ObserveRowsMode(PortId, Rows, StopKey, 0);
    end;

    local procedure TableAfter(): Text
    var
        Party: Record "XP ROZ Party";
        Result: Text;
    begin
        if Party.FindSet() then
            repeat
                if Result <> '' then
                    Result += '|';
                Result += Party."No." + ':' + Party.Name + ':' + Party.City;
            until Party.Next() = 0;
        exit(Result);
    end;

    // Mode: the write of the XP ROR Write port (0 none), see its OnAfterGetRecord.
    local procedure ObserveRowsMode(PortId: Integer; Rows: Integer; StopKey: Code[20]; Mode: Integer)
    var
        Party: Record "XP ROZ Party";
        Data: Text;
        Name: Text;
    begin
        SeedParties();
        case Rows of
            0:
                Party.SetRange("No.", 'NONE');
            1:
                Party.SetRange("No.", 'C1');
            2:
                Party.SetFilter("No.", 'C1|C2');
        end;
        Log.Reset(StopKey, Mode);
        Name := Format(Rows) + ' rows ';
        // The write ports export outside a TryFunction: a Delete of a database row is not part of what the cell asks.
        if Mode = 0 then begin
            Observer.Observe(Name + 'export', Format(TryExport(PortId, Party, Data)));
            Observer.ObserveError(Name + 'export');
        end else
            ExportData(PortId, Party, Data);
        Observer.Observe(Name + 'data', Data);
        Observer.Observe(Name + 'log', Log.GetLines());
        if Mode <> 0 then
            Observer.Observe(Name + 'table', TableAfter());
    end;

    [Test]
    procedure ROR_NoTrigger_ZeroToThreeRows()
    begin
        ObserveRows(Xmlport::"XP ROR No Trigger", 0, '');
        ObserveRows(Xmlport::"XP ROR No Trigger", 1, '');
        ObserveRows(Xmlport::"XP ROR No Trigger", 2, '');
        ObserveRows(Xmlport::"XP ROR No Trigger", 3, '');
        Observer.Expect('0 rows export', 'Yes');
        Observer.Expect('0 rows export|text', '');
        Observer.Expect('0 rows export|code', '');
        Observer.Expect('0 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('0 rows log', 'post:');
        Observer.Expect('1 rows export', 'Yes');
        Observer.Expect('1 rows export|text', '');
        Observer.Expect('1 rows export|code', '');
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('1 rows log', 'post:C1');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'post:C2');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_LoggingTrigger_ZeroToThreeRows()
    begin
        ObserveRows(Xmlport::"XP ROR Logging Trigger", 0, '');
        ObserveRows(Xmlport::"XP ROR Logging Trigger", 1, '');
        ObserveRows(Xmlport::"XP ROR Logging Trigger", 2, '');
        ObserveRows(Xmlport::"XP ROR Logging Trigger", 3, '');
        Observer.Expect('0 rows export', 'Yes');
        Observer.Expect('0 rows export|text', '');
        Observer.Expect('0 rows export|code', '');
        Observer.Expect('0 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('0 rows log', 'post:');
        Observer.Expect('1 rows export', 'Yes');
        Observer.Expect('1 rows export|text', '');
        Observer.Expect('1 rows export|code', '');
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('1 rows log', 'agr:C1|post:C1');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1|post:C2');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Skip_FirstRow()
    begin
        ObserveRows(Xmlport::"XP ROR Skip", 1, 'C1');
        ObserveRows(Xmlport::"XP ROR Skip", 2, 'C1');
        ObserveRows(Xmlport::"XP ROR Skip", 3, 'C1');
        Observer.Expect('1 rows export', 'Yes');
        Observer.Expect('1 rows export|text', '');
        Observer.Expect('1 rows export|code', '');
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('1 rows log', 'agr:C1|post:C1');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('2 rows log', 'agr:C1|post:C2');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Skip_SecondRow()
    begin
        ObserveRows(Xmlport::"XP ROR Skip", 2, 'C2');
        ObserveRows(Xmlport::"XP ROR Skip", 3, 'C2');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1|post:C2');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Skip_ThirdRow()
    begin
        ObserveRows(Xmlport::"XP ROR Skip", 3, 'C3');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Break_FirstRow()
    begin
        ObserveRows(Xmlport::"XP ROR Break", 1, 'C1');
        ObserveRows(Xmlport::"XP ROR Break", 2, 'C1');
        ObserveRows(Xmlport::"XP ROR Break", 3, 'C1');
        Observer.Expect('1 rows export', 'Yes');
        Observer.Expect('1 rows export|text', '');
        Observer.Expect('1 rows export|code', '');
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('1 rows log', 'agr:C1|post:C1');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('2 rows log', 'agr:C1|post:C1');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('3 rows log', 'agr:C1|post:C1');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Break_SecondRow()
    begin
        ObserveRows(Xmlport::"XP ROR Break", 2, 'C2');
        ObserveRows(Xmlport::"XP ROR Break", 3, 'C2');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1|post:C2');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Break_ThirdRow()
    begin
        ObserveRows(Xmlport::"XP ROR Break", 3, 'C3');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Quit_FirstRow()
    begin
        ObserveRows(Xmlport::"XP ROR Quit", 1, 'C1');
        ObserveRows(Xmlport::"XP ROR Quit", 2, 'C1');
        ObserveRows(Xmlport::"XP ROR Quit", 3, 'C1');
        Observer.Expect('1 rows export', 'Yes');
        Observer.Expect('1 rows export|text', '');
        Observer.Expect('1 rows export|code', '');
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('1 rows log', 'agr:C1');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('2 rows log', 'agr:C1');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('3 rows log', 'agr:C1');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Quit_SecondRow()
    begin
        ObserveRows(Xmlport::"XP ROR Quit", 2, 'C2');
        ObserveRows(Xmlport::"XP ROR Quit", 3, 'C2');
        Observer.Expect('2 rows export', 'Yes');
        Observer.Expect('2 rows export|text', '');
        Observer.Expect('2 rows export|code', '');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1|post:C2');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Quit_ThirdRow()
    begin
        ObserveRows(Xmlport::"XP ROR Quit", 3, 'C3');
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1|post:C2');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_EmptyTrigger_ThreeRows()
    var
        Party: Record "XP ROZ Party";
        Data: Text;
    begin
        SeedParties();
        Observer.Observe('3 rows export', Format(TryExport(Xmlport::"XP ROZ Fields", Party, Data)));
        Observer.ObserveError('3 rows export');
        Observer.Observe('3 rows data', Data);
        Observer.Expect('3 rows export', 'Yes');
        Observer.Expect('3 rows export|text', '');
        Observer.Expect('3 rows export|code', '');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_NameAssignedNoModify()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 1, '', 1);
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 1);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 1);
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>X</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('1 rows log', 'agr:C1:First & Co|end:C1:X|post:C1:X');
        Observer.Expect('1 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>X</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:X|post:C2:Second');
        Observer.Expect('2 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>X</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:X|post:C2:Second');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_ModifyNonKeyField()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 1, '', 2);
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 2);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 2);
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Changed</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('1 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C1:First & Co');
        Observer.Expect('1 rows table', 'C1:First & Co:Changed|C2:Second:|C3:Third:Paris');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Changed</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C2:Second');
        Observer.Expect('2 rows table', 'C1:First & Co:Changed|C2:Second:|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Changed</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C2:Second');
        Observer.Expect('3 rows table', 'C1:First & Co:Changed|C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_OtherVariableModifiesSecondRow()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 3);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 3);
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C2:Other2');
        Observer.Expect('2 rows table', 'C1:First & Co:Gent|C2:Other2:|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C2:Other2');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C2:Other2:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_DeleteCurrentRow()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 1, '', 4);
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 4);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 4);
        Observer.Expect('1 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('1 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C1:First & Co');
        Observer.Expect('1 rows table', 'C2:Second:|C3:Third:Paris');
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C2:Second');
        Observer.Expect('2 rows table', 'C2:Second:|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C2:Second');
        Observer.Expect('3 rows table', 'C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_OtherVariableDeletesSecondRow()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 5);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 5);
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C1:First & Co');
        Observer.Expect('2 rows table', 'C1:First & Co:Gent|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C3:Third');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_GetThirdRow()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 6);
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C3</No>|  <Name>Third</Name>|  <City>Paris</City>|  <CountryRegion>FR</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C3:Third|post:C3:Third');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_NextInBody()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 7);
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C2</No>|  <Name>Second</Name>|  <City />|  <CountryRegion>DE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C2:Second|post:C3:Third');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_SetRangeExcludesSecondRow()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 8);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 8);
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C1:First & Co');
        Observer.Expect('2 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C3:Third');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;

    [Test]
    procedure ROR_Write_SetCurrentKeyDescending()
    begin
        ObserveRowsMode(Xmlport::"XP ROR Write", 2, '', 9);
        ObserveRowsMode(Xmlport::"XP ROR Write", 3, '', 9);
        Observer.Expect('2 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('2 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C1:First & Co');
        Observer.Expect('2 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Expect('3 rows data', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('3 rows log', 'agr:C1:First & Co|end:C1:First & Co|post:C1:First & Co');
        Observer.Expect('3 rows table', 'C1:First & Co:Gent|C2:Second:|C3:Third:Paris');
        Observer.Verify();
    end;
}
