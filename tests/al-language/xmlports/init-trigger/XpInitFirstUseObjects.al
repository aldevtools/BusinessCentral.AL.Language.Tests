// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/xmlport/devenv-oninitxmlport-xmlport-trigger
// Scope: in-scope
// Fixtures used: none. Objects of the tests in XpInitFirstUseTests.al (this folder).
// local object: the moment OnInitXmlPort of these xmlports runs is what is under test.
// BC versions: 27, 28, 29

table 60017 "XPI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// Keeps the trigger log, and what OnInitXmlPort of the ports below does. It holds both over an error.
codeunit 60281 "XPI Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        InitAction: Text;
        InitTimes: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Mark(Entry: Text): Text
    begin
        Add(Entry);
        exit(Entry);
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    // The next Times runs of OnInitXmlPort do NewAction (quit, skip, break, unbound, error, insert, inserterror, filter).
    procedure Arm(NewAction: Text; Times: Integer)
    begin
        Entries := '';
        InitAction := NewAction;
        InitTimes := Times;
    end;

    procedure NextAction(): Text
    begin
        if InitTimes <= 0 then
            exit('');
        InitTimes -= 1;
        exit(' ' + InitAction);
    end;
}

xmlport 60000 "XPI Port"
{
    Direction = Both;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V)
            {
                MinOccurs = Zero;

                trigger OnBeforePassVariable()
                begin
                    V := Val;
                end;

                trigger OnAfterAssignVariable()
                begin
                    Log.Add('v ' + V);
                end;
            }
            tableelement(Row; "XPI Row")
            {
                MinOccurs = Zero;
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('row ' + Format(Row.Id));
                end;
            }
        }
    }

    trigger OnInitXmlPort()
    var
        NewRow: Record "XPI Row";
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        Val := 'i';
        case What of
            ' quit':
                currXMLport.Quit();
            ' skip':
                currXMLport.Skip();
            ' break':
                currXMLport.Break();
            ' unbound':
                currXMLport.BreakUnbound();
            ' error':
                Error('init failed');
            ' insert', ' inserterror':
                begin
                    NewRow.Id := 77;
                    NewRow.Insert();
                    if What = ' inserterror' then
                        Error('init failed after insert');
                end;
            ' filter':
                Row.SetRange(Id, 2);
        end;
        Log.Add('init end');
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre ' + Val);
    end;

    trigger OnPostXmlPort()
    begin
        Log.Add('post ' + Val);
    end;

    var
        Log: Codeunit "XPI Log";
        Val: Text;

    procedure SetVal(NewVal: Text)
    begin
        Val := NewVal;
        Log.Add('set ' + NewVal);
    end;

    procedure GetVal(): Text
    begin
        Log.Add('get ' + Val);
        exit(Val);
    end;
}

xmlport 60001 "XPI Text Port"
{
    Direction = Both;
    Format = VariableText;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XPI Row")
            {
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { }
            }
        }
    }

    trigger OnInitXmlPort()
    begin
        Log.Add('init');
        currXMLport.FieldSeparator('|');
        currXMLport.FieldDelimiter('*');
        currXMLport.RecordSeparator('#');
        currXMLport.TableSeparator('~');
        currXMLport.Filename('init.txt');
        currXMLport.TextEncoding(TextEncoding::UTF8);
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "XPI Log";
}

xmlport 60002 "XPI Page Port"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XPI Row")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Shown; Val) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        case What of
            ' quit':
                currXMLport.Quit();
            ' skip':
                currXMLport.Skip();
            ' break':
                currXMLport.Break();
            ' unbound':
                currXMLport.BreakUnbound();
            ' error':
                Error('init failed');
        end;
        Log.Add('init end');
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre ' + Val);
    end;

    var
        Log: Codeunit "XPI Log";
        Val: Text;

    procedure SetVal(NewVal: Text)
    begin
        Val := NewVal;
        Log.Add('set ' + NewVal);
    end;
}

// A SingleInstance codeunit that keeps an XmlPort variable over calls.
codeunit 60282 "XPI Holder"
{
    SingleInstance = true;

    var
        Port: XmlPort "XPI Port";

    procedure SetVal(NewVal: Text)
    begin
        Port.SetVal(NewVal);
    end;

    procedure GetVal(): Text
    begin
        exit(Port.GetVal());
    end;

    procedure Reset()
    begin
        Clear(Port);
    end;

    procedure ResetAll()
    begin
        ClearAll();
    end;
}

// Uses the held XmlPort variable inside Codeunit.Run, so that the caller goes on after an error.
codeunit 60283 "XPI Run Holder"
{
    trigger OnRun()
    var
        Holder: Codeunit "XPI Holder";
    begin
        Holder.SetVal('run');
    end;
}

xmlport 60003 "XPI Encoding Port"
{
    Direction = Both;
    Format = VariableText;
    TextEncoding = WINDOWS;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XPI Row")
            {
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { }
            }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        case What of
            ' utf8':
                currXMLport.TextEncoding(TextEncoding::UTF8);
            ' utf16':
                currXMLport.TextEncoding(TextEncoding::UTF16);
        end;
    end;

    var
        Log: Codeunit "XPI Log";
}

page 60003 "XPI Host Page"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content) { }
    }

    actions
    {
        area(Processing)
        {
            action(SetX)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('[set]');
                    Port.SetVal('x');
                end;
            }
            action(GetX)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('[get]');
                    Port.GetVal();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    var
        Log: Codeunit "XPI Log";
        Port: XmlPort "XPI Port";
}

report 60003 "XPI Host Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Log.Add('[init report]');
    end;

    trigger OnPreReport()
    begin
        Log.Add('[pre report]');
        Port.SetVal('x');
    end;

    trigger OnPostReport()
    begin
        Log.Add('[post report]');
        Port.GetVal();
    end;

    var
        Log: Codeunit "XPI Log";
        Port: XmlPort "XPI Port";
}
