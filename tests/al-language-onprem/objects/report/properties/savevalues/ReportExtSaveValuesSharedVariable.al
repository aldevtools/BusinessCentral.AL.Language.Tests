// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-saveasxml-method
// Scope: in-scope, but ONLY for a Target = OnPrem app (File, TemporaryPath)
// Fixtures used: Probe Observer (codeunit 69160); own table 98260, report 98261, report extension 98262, codeunits 98263-98264
// Probe (runner PR 10269 review round 1, H3; al-runner issue 6924): a report extension that changes the run (OnPreReport) adds request
//   page controls on protected variables of the base report (Text[30], Integer) that no base control shows; the base page has
//   SaveValues = true. The handler sets the controls and closes the page with TestRequestPage.SaveAsXml. Observed: the value the run sees
//   (OnPreReport of base and extension, a dataset column of the extension), what the next run's request page shows, the RunRequestPage
//   parameters text after that, and a SaveAsXml without SetValue. Y60ReportExtSaveAsXml.al pins the same for a variable of the extension.
// Facts (local BC 27.5, 28.5 and 29.0, same values on all three): the values set before SaveAsXml reach OnPreReport of base and extension
//   and the extension's columns; the close by SaveAsXml saves them: the next run opens with them, and a SaveAsXml without SetValue uses
//   them. RunRequestPage with no parameters text opens with the defaults and returns <Field name="SharedText" /> and 0, not the saved values.
// BC versions: 27, 28, 29

table 98260 "RXS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 98263 "RXS Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

report 98261 "RXS Saved Base"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(Header; "RXS Row")
        {
            column(HName; Name) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(ShowAll; ShowAll) { ApplicationArea = All; }
                }
            }
        }
    }

    protected var
        SharedText: Text[30];
        SharedInt: Integer;

    var
        ShowAll: Boolean;
        Log: Codeunit "RXS Log";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport showall=' + Format(ShowAll) + ' text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

reportextension 98262 "RXS Saved E" extends "RXS Saved Base"
{
    dataset
    {
        add(Header)
        {
            column(SharedCol; SharedText) { }
            column(SharedIntCol; SharedInt) { }
        }
    }

    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(SavText; SharedText) { ApplicationArea = All; }
                field(SavInt; SharedInt) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RXS Log";

    trigger OnPreReport()
    begin
        Log.Add('ext PreReport text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

codeunit 98264 "RXS SaveValues SaveAsXml"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RXS Log";
        ParametersFile: Text;
        DataFile: Text;
        Step: Integer;

    local procedure Prepare()
    begin
        Commit();
        ParametersFile := TemporaryPath() + 'rxs-params.xml';
        DataFile := TemporaryPath() + 'rxs-data.xml';
        if Exists(ParametersFile) then
            Erase(ParametersFile);
        if Exists(DataFile) then
            Erase(DataFile);
    end;

    local procedure Seed()
    var
        Row: Record "RXS Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Log.Take();
    end;

    // The file as text, lines joined by |, without the byte order mark.
    local procedure FileText(Name: Text): Text
    var
        SaveFile: File;
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        if not Exists(Name) then
            exit('<no file>');
        SaveFile.Open(Name);
        SaveFile.CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Result += Line + '|';
        end;
        SaveFile.Close();
        exit(CopyStr(Result, 4));
    end;

    // The data rows of the data file (after the schema).
    local procedure Rows(Content: Text): Text
    var
        Line: Text;
        Result: Text;
        After: Boolean;
    begin
        foreach Line in Content.Split('|') do begin
            if After then
                Result += Line.Trim() + '|';
            if Line.Contains('</xs:schema>') then
                After := true;
        end;
        exit(Result);
    end;

    local procedure Options(Parameters: Text): Text
    var
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartAt := Parameters.IndexOf('<Options>');
        EndAt := Parameters.IndexOf('</Options>');
        if (StartAt = 0) or (EndAt = 0) then
            exit('<no options>');
        exit(CopyStr(Parameters, StartAt + 9, EndAt - StartAt - 9));
    end;

    local procedure RunStep(var Observer: Codeunit "Probe Observer"; Name: Text; NewStep: Integer)
    begin
        Prepare();
        Step := NewStep;
        Report.Run(Report::"RXS Saved Base");
        Observer.Observe(Name + ' rows', Rows(FileText(DataFile)));
        Observer.Observe(Name + ' log', Log.Take());
    end;

    [Test]
    [HandlerFunctions('SavedHandler')]
    procedure SaveValues_SaveAsXmlClose_ThenNextRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RunStep(Observer, 'set and saveasxml', 1);
        RunStep(Observer, 'next run cancel', 3);
        RunStep(Observer, 'saveasxml only', 2);
        Step := 4;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXS Saved Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set and saveasxml rows', '<Result>|<HName>one</HName>|<SharedCol>kept</SharedCol>|<SharedIntCol>7</SharedIntCol>|</Result>|</DataSet>||');
        Observer.Expect('set and saveasxml log', 'open showall=[No] text=[] int=[0];base PreReport showall=Yes text=kept int=7;ext PreReport text=kept int=7;');
        Observer.Expect('next run cancel rows', '');
        Observer.Expect('next run cancel log', 'open showall=[Yes] text=[kept] int=[7];');
        Observer.Expect('saveasxml only rows', '<Result>|<HName>one</HName>|<SharedCol>kept</SharedCol>|<SharedIntCol>7</SharedIntCol>|</Result>|</DataSet>||');
        Observer.Expect('saveasxml only log', 'open showall=[Yes] text=[kept] int=[7];base PreReport showall=Yes text=kept int=7;ext PreReport text=kept int=7;');
        Observer.Expect('runrequestpage options', '<Field name="ShowAll">false</Field><Field name="SharedText" /><Field name="SharedInt">0</Field>');
        Observer.Expect('runrequestpage log', 'open showall=[No] text=[] int=[0];');
        Observer.Verify();
    end;

    // Step 1: set ShowAll, SavText, SavInt, then SaveAsXml. Step 2: SaveAsXml only. Step 3: read, then Cancel. Step 4: read, then OK.
    [RequestPageHandler]
    procedure SavedHandler(var RP: TestRequestPage "RXS Saved Base")
    begin
        Log.Add('open showall=[' + RP.ShowAll.Value() + '] text=[' + RP.SavText.Value() + '] int=[' + RP.SavInt.Value() + ']');
        case Step of
            1:
                begin
                    RP.ShowAll.SetValue(true);
                    RP.SavText.SetValue('kept');
                    RP.SavInt.SetValue(7);
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            2:
                RP.SaveAsXml(ParametersFile, DataFile);
            3:
                RP.Cancel().Invoke();
            4:
                RP.OK().Invoke();
        end;
    end;
}
