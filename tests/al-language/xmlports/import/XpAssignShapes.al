// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/xmlport/devenv-onafterassignfield-xmlport-trigger
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoupdate-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup (60019), Temp Blob (System Application), enum 59451 "XP AAV Enum"
//   (XpAfterAssignValidatedField.al); own tables 74829 and 74830, codeunits 74829 and 74830, xmlports 74829 to 74881, test codeunits 74831 to 74834.
// local object: the fields' OnValidate triggers, the ports' properties and the triggers of their nodes are what is under test.
// Probe: al-runner issue 11634. The shapes of an Xml import that XpAfterAssignValidatedField.al leaves out and the review of al-runner
//   pull request 12060 asked for. That file holds the order of assignment, OnAfterAssignField and validation for one field node right below
//   its table element; this one holds what stands around such a node.
// Area, as a matrix (E = fieldelement, A = fieldattribute; test names are <port>_<document>_<what the trigger does>):
//   Update Tests: a row that is in the table, a new one, both, the same key twice, with the text, the integer, both or only the key in the
//     document x AutoUpdate (alone, with AutoReplace, AutoSave = false, FieldValidate = No, without triggers, the key as a later element) and
//     AutoReplace x a trigger or an OnValidate that sets its own field, another field the document carries or not, or adds to what is stored.
//   Below Tests: a field element with a text attribute, a field attribute, a text element or a field element below it, the lower node
//     validated or not x the upper field validated or not x Skip, Break, BreakUnbound, Quit, Error and a new value in the upper trigger, and
//     Skip, Break, BreakUnbound in the lower one.
//   Request Tests: Skip, Break, BreakUnbound (and Quit) in OnAfterInitRecord, in a text element or attribute, in a field without and with
//     validation, each followed by validated fields, by a leaf text element, a text element around a field or a table element, a text
//     attribute, a nested table element, a text element after the rows; and a nested table element with and without LinkTable between the
//     request and the validated field, with and without fields in the document.
//   Blank Tests: 14 field types without validation, a blank, a space, a value, as element and attribute; a Time element without text:
//     empty, self-closing, spaces, tab, line feed x FormatEvaluate Xml and Legacy x PreserveWhiteSpace x with an attribute below it.
// Each result is: outcome ## rows in both tables (row 9 stands there before) ## trace. In the trace A. is the assign trigger with the value it
//   sees, V. is OnValidate with Rec/xRec and the other fields it can read, BI, AI, BM, AM the insert and modify triggers of the table
//   element with Id:FTxt:FInt:FOth, K. the nested table element.
// Facts:
//   AutoUpdate: triggers and OnValidate never see the stored row; after the last node the stored row is read, and only the fields the document
//     carries are written over it. What a trigger or OnValidate puts into a field the document does not carry is lost for a stored row and kept
//     for a new one. A blank attribute counts as not carried. AutoReplace starts from a blank row and keeps what the triggers set.
//   Nodes below a field element: its attributes come first, then its text with OnAfterAssignField and the validation, then the elements below it.
//     Without text but with an element below it, the field gets neither trigger nor validation. Break in its trigger does not stop the elements
//     below it, only the rest of the row; a request in the lower node changes nothing for the row.
//   Skip in OnAfterInitRecord leaves the row out, Break there ends the import, BreakUnbound does nothing. Break in a text element, text
//     attribute, field element or field attribute leaves out the rest of the row and saves it; in an attribute this
//     is the rest of the attributes of its element only, the elements after them still run. Skip and BreakUnbound in those triggers do nothing. Break in a nested row ends that row only.
//   With LinkTable the row is stored before the nested row and modified after the last node; without it the row is stored once, at the end.
//   A blank attribute runs no trigger for any of the 14 types. A Time element without text is 00:00:00 with FormatEvaluate = Xml, also with
//     PreserveWhiteSpace; white space alone fails the schema check. With an attribute below it, it is 0T, and a self-closing one runs no trigger.
// BC versions: 27, 28, 29 (values observed on local BC 28.5; the corpus CI run checks all three)
// singleinstance-shared-on-purpose: every import starts with Log.Reset, and the trace is read by the test that wrote it.

table 74829 "XP AFS Row"
{
    // local object: the fields' OnValidate triggers, which read and set other fields, are under test.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; FTxt; Text[50])
        {
            trigger OnValidate()
            begin
                Log.Add('V.FTxt ' + FTxt + '/' + xRec.FTxt + ' FInt ' + Format(FInt) + '/' + Format(xRec.FInt) + ' FOth ' + FOth + '/' + xRec.FOth);
                case Log.ModeOf('FTxt') of
                    20:
                        Error('validate error');
                    21:
                        FTxt := 'own';
                    22:
                        FInt := 88;
                    23:
                        FOth := CopyStr(FOth + '+', 1, 50);
                    24:
                        FInt := FInt + 1;
                end;
            end;
        }
        field(3; FInt; Integer)
        {
            trigger OnValidate()
            begin
                Log.Add('V.FInt ' + Format(FInt) + '/' + Format(xRec.FInt) + ' FTxt ' + FTxt + '/' + xRec.FTxt);
            end;
        }
        field(4; FOth; Text[50]) { }
        field(5; FTim; Time)
        {
            trigger OnValidate()
            begin
                Log.Add('V.FTim ' + Format(FTim, 0, 9) + '/' + Format(xRec.FTim, 0, 9));
            end;
        }
        field(6; PTxt; Text[50]) { }
        field(7; PCod; Code[20]) { }
        field(8; PInt; Integer) { }
        field(9; PDec; Decimal) { }
        field(10; PBoo; Boolean) { }
        field(11; PDat; Date) { }
        field(12; POpt; Option) { OptionMembers = Zero,One,Two; }
        field(13; PEnu; Enum "XP AAV Enum") { }
        field(14; PGui; Guid) { }
        field(15; PBig; BigInteger) { }
        field(16; PDtm; DateTime) { }
        field(17; PTim; Time) { }
        field(18; PDur; Duration) { }
        field(19; PDfo; DateFormula) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Log: Codeunit "XP AFS Log";

    trigger OnInsert()
    begin
        Log.Add('T.Insert ' + Format(Id));
    end;

    trigger OnModify()
    begin
        Log.Add('T.Modify ' + Format(Id));
    end;
}

table 74830 "XP AFS Kid"
{
    // local object: the table of a nested, linked table element; its inserts are logged.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Parent; Integer) { }
        field(2; Line; Integer) { }
        field(3; KTxt; Text[50])
        {
            trigger OnValidate()
            begin
                Log.Add('V.KTxt ' + KTxt);
            end;
        }
    }

    keys
    {
        key(PK; Parent, Line) { Clustered = true; }
    }

    var
        Log: Codeunit "XP AFS Log";

    trigger OnInsert()
    begin
        Log.Add('T.KidInsert ' + Format(Parent) + '/' + Format(Line));
    end;
}

codeunit 74829 "XP AFS Log"
{
    // local object: the trace of the triggers and what the trigger of one node does (used by this file only).
    SingleInstance = true;

    var
        Trace: Text;
        TheMode: Integer;
        TheNode: Text;
        TheDoc: Text;
        ThePort: Integer;

    procedure Reset(Port: Integer; Doc: Text; NewMode: Integer; NodeName: Text)
    begin
        Trace := '';
        ThePort := Port;
        TheDoc := Doc;
        TheMode := NewMode;
        TheNode := NodeName;
    end;

    procedure Add(Line: Text)
    begin
        Trace += Line + ', ';
    end;

    procedure ModeOf(NodeName: Text): Integer
    begin
        if NodeName = TheNode then
            exit(TheMode);
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;

    procedure Doc(): Text
    begin
        exit(TheDoc);
    end;

    procedure Port(): Integer
    begin
        exit(ThePort);
    end;
}

codeunit 74830 "XP AFS Runner"
{
    // local object: one import per Codeunit.Run, so a failed import is rolled back.
    trigger OnRun()
    var
        Log: Codeunit "XP AFS Log";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Log.Doc());
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Xmlport.Import(Log.Port(), InS);
    end;
}

xmlport 74829 "XP AFS E Update"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74830 "XP AFS E Update Plain"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74831 "XP AFS E Update No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74832 "XP AFS E Update Replace"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                AutoReplace = true;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74833 "XP AFS E Update NoSave"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                AutoSave = false;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74834 "XP AFS E Replace"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoReplace = true;
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74835 "XP AFS A Update"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74836 "XP AFS A Update Plain"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74837 "XP AFS A Update No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74838 "XP AFS A Update NoSave"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                AutoSave = false;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74839 "XP AFS A Replace"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoReplace = true;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74840 "XP AFS E Update KeyLast"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                AutoUpdate = true;
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74841 "XP AFS Below TextAttr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    textattribute(Unit)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74842 "XP AFS Below TextAttr No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    textattribute(Unit)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74843 "XP AFS Below FieldAttr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    fieldattribute(FOth; Row.FOth)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                            case Log.ModeOf('FOth') of
                                1:
                                    Row.FOth := 'o2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74844 "XP AFS Below FieldAttr No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    fieldattribute(FOth; Row.FOth)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                            case Log.ModeOf('FOth') of
                                1:
                                    Row.FOth := 'o2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74845 "XP AFS Below CheckedAttr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    fieldattribute(FInt; Row.FInt)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                            case Log.ModeOf('FInt') of
                                1:
                                    Row.FInt := 2;
                                2:
                                    Row.FTxt := 'seven';
                                3:
                                    Error('trigger error');
                                6:
                                    Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74846 "XP AFS Below CheckedAttr No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    fieldattribute(FInt; Row.FInt)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                            case Log.ModeOf('FInt') of
                                1:
                                    Row.FInt := 2;
                                2:
                                    Row.FTxt := 'seven';
                                3:
                                    Error('trigger error');
                                6:
                                    Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74847 "XP AFS Below TextElem"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    textelement(Unit)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74848 "XP AFS Below TextElem No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    textelement(Unit)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74849 "XP AFS Below FieldElem"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    fieldelement(FOth; Row.FOth)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                            case Log.ModeOf('FOth') of
                                1:
                                    Row.FOth := 'o2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74850 "XP AFS Below FieldElem No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    fieldelement(FOth; Row.FOth)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                            case Log.ModeOf('FOth') of
                                1:
                                    Row.FOth := 'o2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74851 "XP AFS Below CheckedElem"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    fieldelement(FInt; Row.FInt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                            case Log.ModeOf('FInt') of
                                1:
                                    Row.FInt := 2;
                                2:
                                    Row.FTxt := 'seven';
                                3:
                                    Error('trigger error');
                                6:
                                    Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74852 "XP AFS Below CheckedElem No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    fieldelement(FInt; Row.FInt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                            case Log.ModeOf('FInt') of
                                1:
                                    Row.FInt := 2;
                                2:
                                    Row.FTxt := 'seven';
                                3:
                                    Error('trigger error');
                                6:
                                    Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74853 "XP AFS Ask Elem"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                textelement(Head)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Head ' + Head);
                        case Log.ModeOf('Head') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FOth; Row.FOth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74854 "XP AFS Ask Attr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                textattribute(Head)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Head ' + Head);
                        case Log.ModeOf('Head') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FOth; Row.FOth)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74855 "XP AFS Ask Elem No"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                textelement(Head)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Head ' + Head);
                        case Log.ModeOf('Head') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FOth; Row.FOth)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    FieldValidate = No;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74856 "XP AFS Tail Leaf"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Tail)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74857 "XP AFS Tail Wrap Field"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Wrap)
                {
                    MinOccurs = Zero;
                    fieldelement(FInt; Row.FInt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                            case Log.ModeOf('FInt') of
                                1:
                                    Row.FInt := 2;
                                2:
                                    Row.FTxt := 'seven';
                                3:
                                    Error('trigger error');
                                6:
                                    Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74858 "XP AFS Tail Wrap Table"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Wrap)
                {
                    MinOccurs = Zero;
                    tableelement(Kid; "XP AFS Kid")
                    {
                        MinOccurs = Zero;
                        fieldelement(Parent; Kid.Parent)
                        {
                            MinOccurs = Zero;
                        }
                        fieldelement(Line; Kid.Line)
                        {
                            MinOccurs = Zero;
                        }
                        fieldelement(KTxt; Kid.KTxt)
                        {
                            MinOccurs = Zero;
                            trigger OnAfterAssignField()
                            begin
                                Log.Add('A.KTxt ' + Format(Kid.KTxt, 0, 9));
                                case Log.ModeOf('KTxt') of
                                    1:
                                        Kid.KTxt := 'k2';
                                    4:
                                        currXMLport.Skip();
                                    5:
                                        currXMLport.Break();
                                    8:
                                        currXMLport.Quit();
                                    9:
                                        currXMLport.BreakUnbound();
                                end;
                            end;
                        }
                        trigger OnAfterInitRecord()
                        begin
                            Log.Add('K.Init');
                            case Log.ModeOf('KInit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;

                        trigger OnBeforeInsertRecord()
                        begin
                            Log.Add('K.BI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;

                        trigger OnAfterInsertRecord()
                        begin
                            Log.Add('K.AI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;

                        trigger OnBeforeModifyRecord()
                        begin
                            Log.Add('K.BM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;

                        trigger OnAfterModifyRecord()
                        begin
                            Log.Add('K.AM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;
                    }
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74859 "XP AFS Tail Kid Tail"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                tableelement(Kid; "XP AFS Kid")
                {
                    MinOccurs = Zero;
                    fieldelement(Parent; Kid.Parent)
                    {
                        MinOccurs = Zero;
                    }
                    fieldelement(Line; Kid.Line)
                    {
                        MinOccurs = Zero;
                    }
                    fieldelement(KTxt; Kid.KTxt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.KTxt ' + Format(Kid.KTxt, 0, 9));
                            case Log.ModeOf('KTxt') of
                                1:
                                    Kid.KTxt := 'k2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterInitRecord()
                    begin
                        Log.Add('K.Init');
                        case Log.ModeOf('KInit') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        Log.Add('K.BI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        Log.Add('K.AI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        Log.Add('K.BM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterModifyRecord()
                    begin
                        Log.Add('K.AM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;
                }
                textelement(Tail)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74860 "XP AFS Tail Attr Text"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textattribute(Tail)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74861 "XP AFS Tail Attr Leaf"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FTxt; Row.FTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Tail)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74862 "XP AFS Tail Leaf Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FOth; Row.FOth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Tail)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74863 "XP AFS Tail Wrap Field Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FOth; Row.FOth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Wrap)
                {
                    MinOccurs = Zero;
                    fieldelement(FInt; Row.FInt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                            case Log.ModeOf('FInt') of
                                1:
                                    Row.FInt := 2;
                                2:
                                    Row.FTxt := 'seven';
                                3:
                                    Error('trigger error');
                                6:
                                    Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74864 "XP AFS Tail Wrap Table Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FOth; Row.FOth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Wrap)
                {
                    MinOccurs = Zero;
                    tableelement(Kid; "XP AFS Kid")
                    {
                        MinOccurs = Zero;
                        fieldelement(Parent; Kid.Parent)
                        {
                            MinOccurs = Zero;
                        }
                        fieldelement(Line; Kid.Line)
                        {
                            MinOccurs = Zero;
                        }
                        fieldelement(KTxt; Kid.KTxt)
                        {
                            MinOccurs = Zero;
                            trigger OnAfterAssignField()
                            begin
                                Log.Add('A.KTxt ' + Format(Kid.KTxt, 0, 9));
                                case Log.ModeOf('KTxt') of
                                    1:
                                        Kid.KTxt := 'k2';
                                    4:
                                        currXMLport.Skip();
                                    5:
                                        currXMLport.Break();
                                    8:
                                        currXMLport.Quit();
                                    9:
                                        currXMLport.BreakUnbound();
                                end;
                            end;
                        }
                        trigger OnAfterInitRecord()
                        begin
                            Log.Add('K.Init');
                            case Log.ModeOf('KInit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;

                        trigger OnBeforeInsertRecord()
                        begin
                            Log.Add('K.BI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;

                        trigger OnAfterInsertRecord()
                        begin
                            Log.Add('K.AI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;

                        trigger OnBeforeModifyRecord()
                        begin
                            Log.Add('K.BM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;

                        trigger OnAfterModifyRecord()
                        begin
                            Log.Add('K.AM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                        end;
                    }
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74865 "XP AFS Tail Kid Tail Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FOth; Row.FOth)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                tableelement(Kid; "XP AFS Kid")
                {
                    MinOccurs = Zero;
                    fieldelement(Parent; Kid.Parent)
                    {
                        MinOccurs = Zero;
                    }
                    fieldelement(Line; Kid.Line)
                    {
                        MinOccurs = Zero;
                    }
                    fieldelement(KTxt; Kid.KTxt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.KTxt ' + Format(Kid.KTxt, 0, 9));
                            case Log.ModeOf('KTxt') of
                                1:
                                    Kid.KTxt := 'k2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterInitRecord()
                    begin
                        Log.Add('K.Init');
                        case Log.ModeOf('KInit') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        Log.Add('K.BI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        Log.Add('K.AI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        Log.Add('K.BM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterModifyRecord()
                    begin
                        Log.Add('K.AM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;
                }
                textelement(Tail)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74866 "XP AFS Tail Attr Text Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FOth; Row.FOth)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textattribute(Tail)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(FInt; Row.FInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74867 "XP AFS Tail Attr Leaf Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(FOth; Row.FOth)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FOth ' + Format(Row.FOth, 0, 9));
                        case Log.ModeOf('FOth') of
                            1:
                                Row.FOth := 'o2';
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                textelement(Tail)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Tail ' + Tail);
                        case Log.ModeOf('Tail') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74868 "XP AFS Tail Foot"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
            textelement(Foot)
            {
                MinOccurs = Zero;
                textattribute(Note)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Note ' + Note);
                        case Log.ModeOf('Note') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterAssignVariable()
                begin
                    Log.Add('A.Foot ' + Foot);
                    case Log.ModeOf('Foot') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74869 "XP AFS Linked Kid"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                    MinOccurs = Zero;
                }
                textelement(Head)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Head ' + Head);
                        case Log.ModeOf('Head') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                tableelement(Kid; "XP AFS Kid")
                {
                    MinOccurs = Zero;
                    LinkTable = Row;
                    LinkFields = Parent = field(Id);
                    fieldelement(Line; Kid.Line)
                    {
                        MinOccurs = Zero;
                    }
                    fieldelement(KTxt; Kid.KTxt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.KTxt ' + Format(Kid.KTxt, 0, 9));
                            case Log.ModeOf('KTxt') of
                                1:
                                    Kid.KTxt := 'k2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterInitRecord()
                    begin
                        Log.Add('K.Init');
                        case Log.ModeOf('KInit') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        Log.Add('K.BI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        Log.Add('K.AI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        Log.Add('K.BM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterModifyRecord()
                    begin
                        Log.Add('K.AM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74870 "XP AFS Unlinked Kid"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                    MinOccurs = Zero;
                }
                textelement(Head)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignVariable()
                    begin
                        Log.Add('A.Head ' + Head);
                        case Log.ModeOf('Head') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                tableelement(Kid; "XP AFS Kid")
                {
                    MinOccurs = Zero;
                    fieldelement(Line; Kid.Line)
                    {
                        MinOccurs = Zero;
                    }
                    fieldelement(KTxt; Kid.KTxt)
                    {
                        MinOccurs = Zero;
                        trigger OnAfterAssignField()
                        begin
                            Log.Add('A.KTxt ' + Format(Kid.KTxt, 0, 9));
                            case Log.ModeOf('KTxt') of
                                1:
                                    Kid.KTxt := 'k2';
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterInitRecord()
                    begin
                        Log.Add('K.Init');
                        case Log.ModeOf('KInit') of
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        Log.Add('K.BI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        Log.Add('K.AI ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        Log.Add('K.BM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;

                    trigger OnAfterModifyRecord()
                    begin
                        Log.Add('K.AM ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ':' + Kid.KTxt);
                    end;
                }
                fieldelement(FTxt; Row.FTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTxt ' + Format(Row.FTxt, 0, 9));
                        case Log.ModeOf('FTxt') of
                            1:
                                Row.FTxt := 'n2';
                            2:
                                Row.FInt := 77;
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(FInt; Row.FInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FInt ' + Format(Row.FInt, 0, 9));
                        case Log.ModeOf('FInt') of
                            1:
                                Row.FInt := 2;
                            2:
                                Row.FTxt := 'seven';
                            3:
                                Error('trigger error');
                            6:
                                Row.FOth := CopyStr(Row.FOth + '!', 1, 50);
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74871 "XP AFS A Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(PTxt; Row.PTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTxt ' + Format(Row.PTxt, 0, 9));
                        if Log.ModeOf('PTxt') = 1 then
                            Row.PTxt := 'n2';
                    end;
                }
                fieldattribute(PCod; Row.PCod)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PCod ' + Format(Row.PCod, 0, 9));
                        if Log.ModeOf('PCod') = 1 then
                            Row.PCod := 'C2';
                    end;
                }
                fieldattribute(PInt; Row.PInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(PDec; Row.PDec)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDec ' + Format(Row.PDec, 0, 9));
                        if Log.ModeOf('PDec') = 1 then
                            Row.PDec := 2.5;
                    end;
                }
                fieldattribute(PBoo; Row.PBoo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBoo ' + Format(Row.PBoo, 0, 9));
                        if Log.ModeOf('PBoo') = 1 then
                            Row.PBoo := false;
                    end;
                }
                fieldattribute(PDat; Row.PDat)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDat ' + Format(Row.PDat, 0, 9));
                        if Log.ModeOf('PDat') = 1 then
                            Row.PDat := 20240506D;
                    end;
                }
                fieldattribute(POpt; Row.POpt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.POpt ' + Format(Row.POpt, 0, 9));
                        if Log.ModeOf('POpt') = 1 then
                            Row.POpt := Row.POpt::Two;
                    end;
                }
                fieldattribute(PEnu; Row.PEnu)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PEnu ' + Format(Row.PEnu, 0, 9));
                        if Log.ModeOf('PEnu') = 1 then
                            Row.PEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldattribute(PGui; Row.PGui)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PGui ' + Format(Row.PGui, 0, 9));
                        if Log.ModeOf('PGui') = 1 then
                            Row.PGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldattribute(PBig; Row.PBig)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBig ' + Format(Row.PBig, 0, 9));
                        if Log.ModeOf('PBig') = 1 then
                            Row.PBig := 6000000000L;
                    end;
                }
                fieldattribute(PDtm; Row.PDtm)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDtm ' + Format(Row.PDtm, 0, 9));
                        if Log.ModeOf('PDtm') = 1 then
                            Row.PDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldattribute(PTim; Row.PTim)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                fieldattribute(PDur; Row.PDur)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDur ' + Format(Row.PDur, 0, 9));
                        if Log.ModeOf('PDur') = 1 then
                            Row.PDur := 2000;
                    end;
                }
                fieldattribute(PDfo; Row.PDfo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDfo ' + Format(Row.PDfo, 0, 9));
                        if Log.ModeOf('PDfo') = 1 then
                            Evaluate(Row.PDfo, '<2D>');
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74872 "XP AFS E Free"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(PTxt; Row.PTxt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTxt ' + Format(Row.PTxt, 0, 9));
                        if Log.ModeOf('PTxt') = 1 then
                            Row.PTxt := 'n2';
                    end;
                }
                fieldelement(PCod; Row.PCod)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PCod ' + Format(Row.PCod, 0, 9));
                        if Log.ModeOf('PCod') = 1 then
                            Row.PCod := 'C2';
                    end;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PDec; Row.PDec)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDec ' + Format(Row.PDec, 0, 9));
                        if Log.ModeOf('PDec') = 1 then
                            Row.PDec := 2.5;
                    end;
                }
                fieldelement(PBoo; Row.PBoo)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBoo ' + Format(Row.PBoo, 0, 9));
                        if Log.ModeOf('PBoo') = 1 then
                            Row.PBoo := false;
                    end;
                }
                fieldelement(PDat; Row.PDat)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDat ' + Format(Row.PDat, 0, 9));
                        if Log.ModeOf('PDat') = 1 then
                            Row.PDat := 20240506D;
                    end;
                }
                fieldelement(POpt; Row.POpt)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.POpt ' + Format(Row.POpt, 0, 9));
                        if Log.ModeOf('POpt') = 1 then
                            Row.POpt := Row.POpt::Two;
                    end;
                }
                fieldelement(PEnu; Row.PEnu)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PEnu ' + Format(Row.PEnu, 0, 9));
                        if Log.ModeOf('PEnu') = 1 then
                            Row.PEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldelement(PGui; Row.PGui)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PGui ' + Format(Row.PGui, 0, 9));
                        if Log.ModeOf('PGui') = 1 then
                            Row.PGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldelement(PBig; Row.PBig)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBig ' + Format(Row.PBig, 0, 9));
                        if Log.ModeOf('PBig') = 1 then
                            Row.PBig := 6000000000L;
                    end;
                }
                fieldelement(PDtm; Row.PDtm)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDtm ' + Format(Row.PDtm, 0, 9));
                        if Log.ModeOf('PDtm') = 1 then
                            Row.PDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                fieldelement(PDur; Row.PDur)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDur ' + Format(Row.PDur, 0, 9));
                        if Log.ModeOf('PDur') = 1 then
                            Row.PDur := 2000;
                    end;
                }
                fieldelement(PDfo; Row.PDfo)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDfo ' + Format(Row.PDfo, 0, 9));
                        if Log.ModeOf('PDfo') = 1 then
                            Evaluate(Row.PDfo, '<2D>');
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74873 "XP AFS A Free Temp"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                UseTemporary = true;
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(PTxt; Row.PTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTxt ' + Format(Row.PTxt, 0, 9));
                        if Log.ModeOf('PTxt') = 1 then
                            Row.PTxt := 'n2';
                    end;
                }
                fieldattribute(PCod; Row.PCod)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PCod ' + Format(Row.PCod, 0, 9));
                        if Log.ModeOf('PCod') = 1 then
                            Row.PCod := 'C2';
                    end;
                }
                fieldattribute(PInt; Row.PInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(PDec; Row.PDec)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDec ' + Format(Row.PDec, 0, 9));
                        if Log.ModeOf('PDec') = 1 then
                            Row.PDec := 2.5;
                    end;
                }
                fieldattribute(PBoo; Row.PBoo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBoo ' + Format(Row.PBoo, 0, 9));
                        if Log.ModeOf('PBoo') = 1 then
                            Row.PBoo := false;
                    end;
                }
                fieldattribute(PDat; Row.PDat)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDat ' + Format(Row.PDat, 0, 9));
                        if Log.ModeOf('PDat') = 1 then
                            Row.PDat := 20240506D;
                    end;
                }
                fieldattribute(POpt; Row.POpt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.POpt ' + Format(Row.POpt, 0, 9));
                        if Log.ModeOf('POpt') = 1 then
                            Row.POpt := Row.POpt::Two;
                    end;
                }
                fieldattribute(PEnu; Row.PEnu)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PEnu ' + Format(Row.PEnu, 0, 9));
                        if Log.ModeOf('PEnu') = 1 then
                            Row.PEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldattribute(PGui; Row.PGui)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PGui ' + Format(Row.PGui, 0, 9));
                        if Log.ModeOf('PGui') = 1 then
                            Row.PGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldattribute(PBig; Row.PBig)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBig ' + Format(Row.PBig, 0, 9));
                        if Log.ModeOf('PBig') = 1 then
                            Row.PBig := 6000000000L;
                    end;
                }
                fieldattribute(PDtm; Row.PDtm)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDtm ' + Format(Row.PDtm, 0, 9));
                        if Log.ModeOf('PDtm') = 1 then
                            Row.PDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldattribute(PTim; Row.PTim)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                fieldattribute(PDur; Row.PDur)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDur ' + Format(Row.PDur, 0, 9));
                        if Log.ModeOf('PDur') = 1 then
                            Row.PDur := 2000;
                    end;
                }
                fieldattribute(PDfo; Row.PDfo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDfo ' + Format(Row.PDfo, 0, 9));
                        if Log.ModeOf('PDfo') = 1 then
                            Evaluate(Row.PDfo, '<2D>');
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74874 "XP AFS A Free Legacy"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldattribute(Id; Row.Id)
                {
                }
                fieldattribute(PTxt; Row.PTxt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTxt ' + Format(Row.PTxt, 0, 9));
                        if Log.ModeOf('PTxt') = 1 then
                            Row.PTxt := 'n2';
                    end;
                }
                fieldattribute(PCod; Row.PCod)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PCod ' + Format(Row.PCod, 0, 9));
                        if Log.ModeOf('PCod') = 1 then
                            Row.PCod := 'C2';
                    end;
                }
                fieldattribute(PInt; Row.PInt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PInt ' + Format(Row.PInt, 0, 9));
                        case Log.ModeOf('PInt') of
                            1:
                                Row.PInt := 7;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldattribute(PDec; Row.PDec)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDec ' + Format(Row.PDec, 0, 9));
                        if Log.ModeOf('PDec') = 1 then
                            Row.PDec := 2.5;
                    end;
                }
                fieldattribute(PBoo; Row.PBoo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBoo ' + Format(Row.PBoo, 0, 9));
                        if Log.ModeOf('PBoo') = 1 then
                            Row.PBoo := false;
                    end;
                }
                fieldattribute(PDat; Row.PDat)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDat ' + Format(Row.PDat, 0, 9));
                        if Log.ModeOf('PDat') = 1 then
                            Row.PDat := 20240506D;
                    end;
                }
                fieldattribute(POpt; Row.POpt)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.POpt ' + Format(Row.POpt, 0, 9));
                        if Log.ModeOf('POpt') = 1 then
                            Row.POpt := Row.POpt::Two;
                    end;
                }
                fieldattribute(PEnu; Row.PEnu)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PEnu ' + Format(Row.PEnu, 0, 9));
                        if Log.ModeOf('PEnu') = 1 then
                            Row.PEnu := Enum::"XP AAV Enum"::Two;
                    end;
                }
                fieldattribute(PGui; Row.PGui)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PGui ' + Format(Row.PGui, 0, 9));
                        if Log.ModeOf('PGui') = 1 then
                            Row.PGui := '{99999999-2222-3333-4444-555555555555}';
                    end;
                }
                fieldattribute(PBig; Row.PBig)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PBig ' + Format(Row.PBig, 0, 9));
                        if Log.ModeOf('PBig') = 1 then
                            Row.PBig := 6000000000L;
                    end;
                }
                fieldattribute(PDtm; Row.PDtm)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDtm ' + Format(Row.PDtm, 0, 9));
                        if Log.ModeOf('PDtm') = 1 then
                            Row.PDtm := CreateDateTime(20240506D, 010203T);
                    end;
                }
                fieldattribute(PTim; Row.PTim)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                fieldattribute(PDur; Row.PDur)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDur ' + Format(Row.PDur, 0, 9));
                        if Log.ModeOf('PDur') = 1 then
                            Row.PDur := 2000;
                    end;
                }
                fieldattribute(PDfo; Row.PDfo)
                {
                    Occurrence = Optional;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PDfo ' + Format(Row.PDfo, 0, 9));
                        if Log.ModeOf('PDfo') = 1 then
                            Evaluate(Row.PDfo, '<2D>');
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74875 "XP AFS Time Xml"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        case Log.ModeOf('FTim') of
                            1:
                                Row.FTim := 010203T;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74876 "XP AFS Time Xml Attr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    textattribute(Unit)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        case Log.ModeOf('FTim') of
                            1:
                                Row.FTim := 010203T;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    textattribute(Unit2)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit2 ' + Unit2);
                            case Log.ModeOf('Unit2') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74877 "XP AFS Time Xml Keep"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;
    PreserveWhiteSpace = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        case Log.ModeOf('FTim') of
                            1:
                                Row.FTim := 010203T;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74878 "XP AFS Time Xml Keep Attr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;
    PreserveWhiteSpace = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    textattribute(Unit)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        case Log.ModeOf('FTim') of
                            1:
                                Row.FTim := 010203T;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    textattribute(Unit2)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit2 ' + Unit2);
                            case Log.ModeOf('Unit2') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74879 "XP AFS Time Legacy"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Legacy;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        case Log.ModeOf('FTim') of
                            1:
                                Row.FTim := 010203T;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74880 "XP AFS Time Legacy Attr"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Legacy;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                    textattribute(Unit)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit ' + Unit);
                            case Log.ModeOf('Unit') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.FTim ' + Format(Row.FTim, 0, 9));
                        case Log.ModeOf('FTim') of
                            1:
                                Row.FTim := 010203T;
                            4:
                                currXMLport.Skip();
                            5:
                                currXMLport.Break();
                            8:
                                currXMLport.Quit();
                            9:
                                currXMLport.BreakUnbound();
                        end;
                    end;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                    textattribute(Unit2)
                    {
                        Occurrence = Optional;
                        trigger OnAfterAssignVariable()
                        begin
                            Log.Add('A.Unit2 ' + Unit2);
                            case Log.ModeOf('Unit2') of
                                4:
                                    currXMLport.Skip();
                                5:
                                    currXMLport.Break();
                                8:
                                    currXMLport.Quit();
                                9:
                                    currXMLport.BreakUnbound();
                            end;
                        end;
                    }
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('A.PTim ' + Format(Row.PTim, 0, 9));
                        if Log.ModeOf('PTim') = 1 then
                            Row.PTim := 010203T;
                    end;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

xmlport 74881 "XP AFS Time Xml Keep Plain"
{
    // local object: the shape of this port is under test.
    Format = Xml;
    UseRequestPage = false;
    FormatEvaluate = Xml;
    PreserveWhiteSpace = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "XP AFS Row")
            {
                fieldelement(Id; Row.Id)
                {
                }
                fieldelement(FTim; Row.FTim)
                {
                    MinOccurs = Zero;
                }
                fieldelement(PTim; Row.PTim)
                {
                    MinOccurs = Zero;
                }
                fieldelement(PInt; Row.PInt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(PDat; Row.PDat)
                {
                    MinOccurs = Zero;
                }
                fieldelement(PCod; Row.PCod)
                {
                    MinOccurs = Zero;
                }
                fieldelement(PTxt; Row.PTxt)
                {
                    MinOccurs = Zero;
                }
                fieldelement(PBoo; Row.PBoo)
                {
                    MinOccurs = Zero;
                }
                trigger OnAfterInitRecord()
                begin
                    Log.Add('Init');
                    case Log.ModeOf('Init') of
                        4:
                            currXMLport.Skip();
                        5:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            currXMLport.BreakUnbound();
                    end;
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AI ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnBeforeModifyRecord()
                begin
                    Log.Add('BM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;

                trigger OnAfterModifyRecord()
                begin
                    Log.Add('AM ' + Format(Row.Id) + ':' + Row.FTxt + ':' + Format(Row.FInt) + ':' + Row.FOth);
                end;
            }
        }
    }

    var
        Log: Codeunit "XP AFS Log";
}

codeunit 74831 "XP AFS Update Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
    begin
        FixtureCleanup.Initialize();
        Kid.DeleteAll();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.FOth := 'st';
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 19 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
        if Kid.FindSet() then
            repeat
                Result += 'kid ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ' ' + Kid.KTxt + '; ';
            until Kid.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; NodeName: Text): Text
    var
        Log: Codeunit "XP AFS Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, NodeName);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AFS Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt></FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FInt=9 FOth=st; ## Init, A.FTxt , V.FTxt / FInt 0/0 FOth /, BM 9::9:st, T.Modify 9, AM 9::9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>s</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FTxt>m1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:9:st, T.Modify 9, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Both_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n2/n2, BM 9:n2:1:st, T.Modify 9, AM 9:n2:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Both_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Both_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_AppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 6, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth !/!, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_ValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 21, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=own FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:own:9:st, T.Modify 9, AM 9:own:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Both_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Text_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdate_Both_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74829, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, V.FInt 1/1 FTxt /, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt></FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FInt=9 FOth=st; ## Init, V.FTxt / FInt 0/0 FOth /, BM 9::9:st, T.Modify 9, AM 9::9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>s</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FTxt>m1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, V.FInt 5/5 FTxt /, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Text_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Text_ValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 21, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=own FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:own:9:st, T.Modify 9, AM 9:own:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Both_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Text_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdatePlain_Both_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74830, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, A.FInt 1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, A.FInt 1, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt></FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FInt=9 FOth=st; ## Init, A.FTxt , BM 9::9:st, T.Modify 9, AM 9::9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>s</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FTxt>m1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, A.FTxt m1, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n2:9:st, T.Modify 9, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNo_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74831, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt></FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FInt=9 FOth=st; ## Init, A.FTxt , V.FTxt / FInt 0/0 FOth /, BM 9::9:st, T.Modify 9, AM 9::9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>s</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FTxt>m1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:9:st, T.Modify 9, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateReplace_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74832, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9:s:1:st, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt></FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt , V.FTxt / FInt 0/0 FOth /, BM 9::9:st, AM 9::9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>s</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FTxt>m1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:, AI 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:9:st, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateNoSave_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74833, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:, T.Modify 9, AM 9:n1:1:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:, T.Modify 9, AM 9:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FInt=1; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9::1:, T.Modify 9, AM 9::1:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9; ## Init, BM 9::0:, T.Modify 9, AM 9::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt></FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9; ## Init, A.FTxt , V.FTxt / FInt 0/0 FOth /, BM 9::0:, T.Modify 9, AM 9::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>s</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:0:, T.Modify 9, AM 9:s:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FTxt>m1</FTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:, T.Modify 9, AM 9:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Row><Id>1</Id><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BM 1::5:, T.Modify 1, AM 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:0:, T.Modify 9, AM 9:n2:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=77; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:77:, T.Modify 9, AM 9:n1:77:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:, T.Modify 9, AM 9:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=88; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:88:, T.Modify 9, AM 9:n1:88:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EReplace_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74834, '<Root><Row><Id>9</Id><FTxt>n1</FTxt></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FOth=+; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:+, T.Modify 9, AM 9:n1:0:+, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="s" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /><Row Id="1" FTxt="m1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="1" FTxt="n1" /><Row Id="1" FInt="5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:9:st, T.Modify 9, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Both_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n2/n2, BM 9:n2:1:st, T.Modify 9, AM 9:n2:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Both_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Both_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_AppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 6, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth !/!, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_ValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 21, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=own FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:own:9:st, T.Modify 9, AM 9:own:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Both_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Text_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" /></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdate_Both_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74835, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, V.FInt 1/1 FTxt /, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="s" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /><Row Id="1" FTxt="m1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="1" FTxt="n1" /><Row Id="1" FInt="5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, V.FInt 5/5 FTxt /, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Text_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Text_ValidateSetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /></Root>', 21, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=own FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:own:9:st, T.Modify 9, AM 9:own:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Both_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Text_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" /></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdatePlain_Both_ValidateAddsToStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74836, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 24, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, V.FTxt n1/n1 FInt 0/0 FOth /, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, A.FInt 1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=1 FOth=st; ## Init, A.FInt 1, BM 9:s:1:st, T.Modify 9, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="s" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, BM 9:s:9:st, T.Modify 9, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /><Row Id="1" FTxt="m1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, Init, A.FTxt m1, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="1" FTxt="n1" /><Row Id="1" FInt="5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n2:9:st, T.Modify 9, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNo_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74837, '<Root><Row Id="9" FTxt="n1" /></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9:s:1:st, AM 9:s:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BM 9:s:9:st, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="s" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:9:st, AM 9:s:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /><Row Id="1" FTxt="m1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="1" FTxt="n1" /><Row Id="1" FInt="5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:, AI 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:9:st, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AUpdateNoSave_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74838, '<Root><Row Id="9" FTxt="n1" /></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:, T.Modify 9, AM 9:n1:1:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Text()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:, T.Modify 9, AM 9:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Integer()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FInt=1; ## Init, A.FInt 1, V.FInt 1/1 FTxt /, BM 9::1:, T.Modify 9, AM 9::1:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Key()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9; ## Init, BM 9::0:, T.Modify 9, AM 9::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_BlankText()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9; ## Init, BM 9::0:, T.Modify 9, AM 9::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_TextAsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="s" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s; ## Init, A.FTxt s, V.FTxt s/s FInt 0/0 FOth /, BM 9:s:0:, T.Modify 9, AM 9:s:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_NewText()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="1" FTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_ExistingThenNew()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /><Row Id="1" FTxt="m1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=m1; 9 FTxt=n1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:, T.Modify 9, AM 9:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 1:m1:0:, T.Insert 1, AI 1:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_SameKeyTwice()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="1" FTxt="n1" /><Row Id="1" FInt="5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FInt 5, V.FInt 5/5 FTxt /, BM 1::5:, T.Modify 1, AM 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:0:, T.Modify 9, AM 9:n2:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=77; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:77:, T.Modify 9, AM 9:n1:77:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:, T.Modify 9, AM 9:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=88; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:88:, T.Modify 9, AM 9:n1:88:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AReplace_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74839, '<Root><Row Id="9" FTxt="n1" /></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FOth=+; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:0:+, T.Modify 9, AM 9:n1:0:+, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateKeyLast_Both()
    begin
        Initialize();
        Observer.Observe('import', Import(74840, '<Root><Row><FTxt>n1</FTxt><Id>9</Id><FInt>1</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=1 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 1, V.FInt 1/1 FTxt n1/n1, BM 9:n1:1:st, T.Modify 9, AM 9:n1:1:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateKeyLast_Text_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74840, '<Root><Row><FTxt>n1</FTxt><Id>9</Id></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n2 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, BM 9:n2:9:st, T.Modify 9, AM 9:n2:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateKeyLast_Text_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74840, '<Root><Row><FTxt>n1</FTxt><Id>9</Id></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateKeyLast_Text_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74840, '<Root><Row><FTxt>n1</FTxt><Id>9</Id></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 0 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 0:n1:0:, T.Insert 0, AI 0:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateKeyLast_Text_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74840, '<Root><Row><FTxt>n1</FTxt><Id>9</Id></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EUpdateKeyLast_Text_ValidateAppendsStored()
    begin
        Initialize();
        Observer.Observe('import', Import(74840, '<Root><Row><FTxt>n1</FTxt><Id>9</Id></Row></Root>', 23, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=n1 FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BM 9:n1:9:st, T.Modify 9, AM 9:n1:9:st, ');
        Observer.Verify();
    end;

}

codeunit 74832 "XP AFS Below Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
    begin
        FixtureCleanup.Initialize();
        Kid.DeleteAll();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.FOth := 'st';
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 19 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
        if Kid.FindSet() then
            repeat
                Result += 'kid ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ' ' + Kid.KTxt + '; ';
            until Kid.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; NodeName: Text): Text
    var
        Log: Codeunit "XP AFS Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, NodeName);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AFS Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u"></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt , V.FTxt / FInt 0/0 FOth /, A.PInt 3, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 PInt=3; 2 FTxt=n2 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, A.PInt 3, BI 1:n2:0:, T.Insert 1, AI 1:n2:0:, Init, A.Unit u, A.FTxt m1, V.FTxt n2/n2 FInt 0/0 FOth /, A.PInt 3, BI 2:n2:0:, T.Insert 2, AI 2:n2:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=77 PInt=3; 2 FTxt=m1 FInt=77 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.PInt 3, BI 1:n1:77:, T.Insert 1, AI 1:n1:77:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 77/77 FOth /, A.PInt 3, BI 2:m1:77:, T.Insert 2, AI 2:m1:77:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Parent_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=88 PInt=3; 2 FTxt=m1 FInt=88 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:88:, T.Insert 1, AI 1:n1:88:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.PInt 3, BI 2:m1:88:, T.Insert 2, AI 2:m1:88:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttr_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74841, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u"></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt , A.PInt 3, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 PInt=3; 2 FTxt=n2 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n2:0:, T.Insert 1, AI 1:n2:0:, Init, A.Unit u, A.FTxt m1, A.PInt 3, BI 2:n2:0:, T.Insert 2, AI 2:n2:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextAttrNo_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74842, '<Root><Row><Id>1</Id><FTxt Unit="u">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt Unit="u">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.Unit u, A.FTxt m1, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1"></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt , V.FTxt / FInt 0/0 FOth o1/o1, A.PInt 3, BI 1::0:o1, T.Insert 1, AI 1::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FOth=o1 PInt=3; 2 FTxt=n2 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n2:0:o1, T.Insert 1, AI 1:n2:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt n2/n2 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:n2:0:o1, T.Insert 2, AI 2:n2:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=77 FOth=o1 PInt=3; 2 FTxt=m1 FInt=77 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth o1/o1, A.PInt 3, BI 1:n1:77:o1, T.Insert 1, AI 1:n1:77:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 77/77 FOth o1/o1, A.PInt 3, BI 2:m1:77:o1, T.Insert 2, AI 2:m1:77:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1; 2 FTxt=m1 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Parent_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=88 FOth=o1 PInt=3; 2 FTxt=m1 FInt=88 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:88:o1, T.Insert 1, AI 1:n1:88:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:m1:88:o1, T.Insert 2, AI 2:m1:88:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttr_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74843, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1"></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt , A.PInt 3, BI 1::0:o1, T.Insert 1, AI 1::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FOth=o1 PInt=3; 2 FTxt=n2 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n2:0:o1, T.Insert 1, AI 1:n2:0:o1, Init, A.FOth o1, A.FTxt m1, A.PInt 3, BI 2:n2:0:o1, T.Insert 2, AI 2:n2:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1; 2 FTxt=m1 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldAttrNo_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74844, '<Root><Row><Id>1</Id><FTxt FOth="o1">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FOth="o1">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.FTxt n1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FOth o1, A.FTxt m1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5"></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt , V.FTxt / FInt 5/5 FOth /, A.PInt 3, BI 1::5:, T.Insert 1, AI 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=5 PInt=3; 2 FTxt=n2 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n2/n2 FInt 5/5 FOth /, A.PInt 3, BI 1:n2:5:, T.Insert 1, AI 1:n2:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt n2/n2 FInt 5/5 FOth /, A.PInt 3, BI 2:n2:5:, T.Insert 2, AI 2:n2:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=77 PInt=3; 2 FTxt=m1 FInt=77 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.PInt 3, BI 1:n1:77:, T.Insert 1, AI 1:n1:77:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 77/77 FOth /, A.PInt 3, BI 2:m1:77:, T.Insert 2, AI 2:m1:77:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Parent_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=88 PInt=3; 2 FTxt=m1 FInt=88 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:88:, T.Insert 1, AI 1:n1:88:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, A.PInt 3, BI 2:m1:88:, T.Insert 2, AI 2:m1:88:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttr_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74845, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, V.FTxt n1/n1 FInt 5/5 FOth /, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, V.FTxt m1/m1 FInt 5/5 FOth /, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5"></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt , A.PInt 3, BI 1::5:, T.Insert 1, AI 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=5 PInt=3; 2 FTxt=n2 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n2:5:, T.Insert 1, AI 1:n2:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, A.PInt 3, BI 2:n2:5:, T.Insert 2, AI 2:n2:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 4, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 5, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedAttrNo_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74846, '<Root><Row><Id>1</Id><FTxt FInt="5">n1</FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt FInt="5">m1</FTxt><PInt>3</PInt></Row></Root>', 9, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FInt 5, V.FInt 5/5 FTxt /, A.FTxt m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt><Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.PInt 3, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 PInt=3; 2 FTxt=n2 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n2:0:, T.Insert 1, AI 1:n2:0:, Init, A.FTxt m1, V.FTxt n2/n2 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:n2:0:, T.Insert 2, AI 2:n2:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=77 PInt=3; 2 FTxt=m1 FInt=77 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.Unit u, A.PInt 3, BI 1:n1:77:, T.Insert 1, AI 1:n1:77:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 77/77 FOth /, A.Unit u, A.PInt 3, BI 2:m1:77:, T.Insert 2, AI 2:m1:77:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Parent_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=88 PInt=3; 2 FTxt=m1 FInt=88 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:88:, T.Insert 1, AI 1:n1:88:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:m1:88:, T.Insert 2, AI 2:m1:88:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 4, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 5, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElem_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74847, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 9, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt><Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.PInt 3, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 PInt=3; 2 FTxt=n2 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n2:0:, T.Insert 1, AI 1:n2:0:, Init, A.FTxt m1, A.Unit u, A.PInt 3, BI 2:n2:0:, T.Insert 2, AI 2:n2:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=m1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, A.Unit u, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 4, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 5, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowTextElemNo_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74848, '<Root><Row><Id>1</Id><FTxt>n1<Unit>u</Unit></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<Unit>u</Unit></FTxt><PInt>3</PInt></Row></Root>', 9, 'Unit'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 2 FTxt=m1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.Unit u, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt m1, A.Unit u, A.PInt 3, BI 2:m1:0:, T.Insert 2, AI 2:m1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt><FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.PInt 3, BI 1::0:o1, T.Insert 1, AI 1::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FOth=o1 PInt=3; 2 FTxt=n2 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n2:0:o1, T.Insert 1, AI 1:n2:0:o1, Init, A.FTxt m1, V.FTxt n2/n2 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:n2:0:o1, T.Insert 2, AI 2:n2:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=77 FOth=o1 PInt=3; 2 FTxt=m1 FInt=77 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:77:o1, T.Insert 1, AI 1:n1:77:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 77/77 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:77:o1, T.Insert 2, AI 2:m1:77:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1; 2 FTxt=m1 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Parent_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=88 FOth=o1 PInt=3; 2 FTxt=m1 FInt=88 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:88:o1, T.Insert 1, AI 1:n1:88:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:88:o1, T.Insert 2, AI 2:m1:88:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElem_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74849, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt><FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth o1, A.PInt 3, BI 1::0:o1, T.Insert 1, AI 1::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FOth=o1 PInt=3; 2 FTxt=n2 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n2:0:o1, T.Insert 1, AI 1:n2:0:o1, Init, A.FTxt m1, A.FOth o1, A.PInt 3, BI 2:n2:0:o1, T.Insert 2, AI 2:n2:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1; 2 FTxt=m1 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, A.FOth o1, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowFieldElemNo_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74850, '<Root><Row><Id>1</Id><FTxt>n1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FOth>o1</FOth></FTxt><PInt>3</PInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FOth=o1 PInt=3; 2 FTxt=m1 FOth=o1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FOth o1, A.PInt 3, BI 1:n1:0:o1, T.Insert 1, AI 1:n1:0:o1, Init, A.FTxt m1, A.FOth o1, A.PInt 3, BI 2:m1:0:o1, T.Insert 2, AI 2:m1:0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt><FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.PInt 3, BI 1::5:, T.Insert 1, AI 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=5 PInt=3; 2 FTxt=n2 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n2/n2 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n2/n2, A.PInt 3, BI 1:n2:5:, T.Insert 1, AI 1:n2:5:, Init, A.FTxt m1, V.FTxt n2/n2 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n2/n2, A.PInt 3, BI 2:n2:5:, T.Insert 2, AI 2:n2:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_SetsOther()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 2, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 77/77 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 77/77 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_Error()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 3, 'FTxt'));
        Observer.Expect('import', 'error trigger error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 8, 'FTxt'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_ValidateError()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 20, 'FTxt'));
        Observer.Expect('import', 'error validate error|Dialog ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Parent_ValidateSetsInteger()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 22, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 4, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 5, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElem_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74851, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 9, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt><FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FInt 5, V.FInt 5/5 FTxt /, A.PInt 3, BI 1::5:, T.Insert 1, AI 1::5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_ParentOnly()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><PInt>3</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.PInt 3, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Parent_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 1, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n2 FInt=5 PInt=3; 2 FTxt=n2 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n2/n2, A.PInt 3, BI 1:n2:5:, T.Insert 1, AI 1:n2:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt n2/n2, A.PInt 3, BI 2:n2:5:, T.Insert 2, AI 2:n2:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Parent_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Parent_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Parent_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Below_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 4, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Below_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 5, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_BelowCheckedElemNo_Below_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74852, '<Root><Row><Id>1</Id><FTxt>n1<FInt>5</FInt></FTxt><PInt>3</PInt></Row><Row><Id>2</Id><FTxt>m1<FInt>5</FInt></FTxt><PInt>3</PInt></Row></Root>', 9, 'FInt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 PInt=3; 2 FTxt=m1 FInt=5 PInt=3; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, A.PInt 3, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt m1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, A.PInt 3, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

}

codeunit 74833 "XP AFS Request Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
    begin
        FixtureCleanup.Initialize();
        Kid.DeleteAll();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.FOth := 'st';
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 19 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
        if Kid.FindSet() then
            repeat
                Result += 'kid ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ' ' + Kid.KTxt + '; ';
            until Kid.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; NodeName: Text): Text
    var
        Log: Codeunit "XP AFS Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, NodeName);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AFS Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_Skip_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_Break_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_Quit_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Init_BreakUnbound_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_Skip_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, Init, A.Head h, BI 2::0:, T.Insert 2, AI 2::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_Break_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, Init, A.Head h, BI 2::0:, T.Insert 2, AI 2::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Head'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_Quit_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Head'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_Head_BreakUnbound_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_FOth_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_FOth_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=o1; 2 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, BI 1::0:o1, T.Insert 1, AI 1::0:o1, Init, A.Head h, A.FOth o1, BI 2::0:o1, T.Insert 2, AI 2::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_FOth_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FOth'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElem_FOth_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74853, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_Skip_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_Break_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 8, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_Quit_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 8, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Init_BreakUnbound_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_Skip_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, Init, A.Head h, BI 2::0:, T.Insert 2, AI 2::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_Break_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, Init, A.Head h, BI 2::0:, T.Insert 2, AI 2::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 8, 'Head'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_Quit_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 8, 'Head'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_Head_BreakUnbound_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FTxt="m1" FInt="5" /></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_FOth_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_FOth_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=o1; 2 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, BI 1::0:o1, T.Insert 1, AI 1::0:o1, Init, A.Head h, A.FOth o1, BI 2::0:o1, T.Insert 2, AI 2::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_FOth_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 8, 'FOth'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskAttr_FOth_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74854, '<Root><Row Id="1" Head="h" FOth="o1" FTxt="n1" FInt="5" /><Row Id="2" Head="h" FOth="o1" FTxt="m1" FInt="5" /></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, V.FTxt m1/m1 FInt 0/0 FOth o1/o1, A.FInt 5, V.FInt 5/5 FTxt m1/m1, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, A.FInt 5, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, A.FInt 5, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_Skip_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_Break_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_Quit_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, A.FInt 5, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, A.FInt 5, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Init_BreakUnbound_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, A.FInt 5, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, A.FInt 5, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, A.FInt 5, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, A.FInt 5, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_Skip_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, A.FInt 5, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, A.FInt 5, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, Init, A.Head h, BI 2::0:, T.Insert 2, AI 2::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_Break_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, Init, A.Head h, BI 2::0:, T.Insert 2, AI 2::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Head'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_Quit_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'Head'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, A.FInt 5, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, A.FInt 5, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_Head_BreakUnbound_CheckedNext()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=m1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, A.FInt 5, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.Head h, A.FTxt m1, A.FInt 5, BI 2:m1:5:, T.Insert 2, AI 2:m1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_FOth_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, A.FInt 5, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, A.FInt 5, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_FOth_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=o1; 2 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, BI 1::0:o1, T.Insert 1, AI 1::0:o1, Init, A.Head h, A.FOth o1, BI 2::0:o1, T.Insert 2, AI 2::0:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_FOth_Quit()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 8, 'FOth'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AskElemNo_FOth_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74855, '<Root><Row><Id>1</Id><Head>h</Head><FOth>o1</FOth><FTxt>n1</FTxt><FInt>5</FInt></Row><Row><Id>2</Id><Head>h</Head><FOth>o1</FOth><FTxt>m1</FTxt><FInt>5</FInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5 FOth=o1; 2 FTxt=m1 FInt=5 FOth=o1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FOth o1, A.FTxt n1, A.FInt 5, BI 1:n1:5:o1, T.Insert 1, AI 1:n1:5:o1, Init, A.Head h, A.FOth o1, A.FTxt m1, A.FInt 5, BI 2:m1:5:o1, T.Insert 2, AI 2:m1:5:o1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_TextNode_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 4, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_TextNode_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 5, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeaf_TextNode_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74856, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FTxt>n1</FTxt><Tail>t</Tail><FInt>5</FInt></Row></Root>', 9, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapField_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74857, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapField_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74857, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapField_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74857, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapField_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74857, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><FInt>5</FInt></Wrap></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_NestedField_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 4, 'KTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_NestedField_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 5, 'KTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTable_NestedField_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74858, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FTxt>n1</FTxt><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 9, 'KTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_NestedField_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 4, 'KTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_NestedField_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 5, 'KTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_NestedField_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 9, 'KTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_TextNode_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 4, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_TextNode_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 5, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTail_TextNode_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74859, '<Root><Row><Id>1</Id><FTxt>n1</FTxt><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FTxt>n1</FTxt><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 9, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_TextNode_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 4, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_TextNode_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 5, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrText_TextNode_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74860, '<Root><Row Id="1" FTxt="n1" Tail="t" FInt="5"></Row><Row Id="2" FTxt="n1" Tail="t" FInt="5"></Row></Root>', 9, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_TextNode_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 4, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_TextNode_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 5, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 2 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, BI 2:n1:0:, T.Insert 2, AI 2:n1:0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeaf_TextNode_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74861, '<Root><Row Id="1" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FTxt="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 9, 'Tail'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 2 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 2:n1:5:, T.Insert 2, AI 2:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeafFree_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74862, '<Root><Row><Id>1</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeafFree_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74862, '<Root><Row><Id>1</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeafFree_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74862, '<Root><Row><Id>1</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailLeafFree_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74862, '<Root><Row><Id>1</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row><Row><Id>2</Id><FOth>n1</FOth><Tail>t</Tail><FInt>5</FInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapFieldFree_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74863, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapFieldFree_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74863, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapFieldFree_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74863, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapFieldFree_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74863, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><FInt>5</FInt></Wrap></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTableFree_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74864, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTableFree_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74864, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTableFree_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74864, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailWrapTableFree_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74864, '<Root><Row><Id>1</Id><FOth>n1</FOth><Wrap><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row><Row><Id>2</Id><FOth>n1</FOth><Wrap><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid></Wrap></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 2/1 k1; ## Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTailFree_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74865, '<Root><Row><Id>1</Id><FOth>n1</FOth><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FOth>n1</FOth><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTailFree_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74865, '<Root><Row><Id>1</Id><FOth>n1</FOth><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FOth>n1</FOth><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTailFree_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74865, '<Root><Row><Id>1</Id><FOth>n1</FOth><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FOth>n1</FOth><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailKidTailFree_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74865, '<Root><Row><Id>1</Id><FOth>n1</FOth><Kid><Parent>1</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>1</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row><Row><Id>2</Id><FOth>n1</FOth><Kid><Parent>2</Parent><Line>1</Line><KTxt>k1</KTxt></Kid><Kid><Parent>2</Parent><Line>2</Line><KTxt>k2</KTxt></Kid><Tail>t</Tail></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; kid 1/2 k2; kid 2/1 k1; kid 2/2 k2; ## Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 1/2:k2, T.KidInsert 1/2, K.AI 1/2:k2, A.Tail t, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, K.Init, A.KTxt k1, V.KTxt k1, K.BI 2/1:k1, T.KidInsert 2/1, K.AI 2/1:k1, K.Init, A.KTxt k2, V.KTxt k2, K.BI 2/2:k2, T.KidInsert 2/2, K.AI 2/2:k2, A.Tail t, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrTextFree_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74866, '<Root><Row Id="1" FOth="n1" Tail="t" FInt="5"></Row><Row Id="2" FOth="n1" Tail="t" FInt="5"></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrTextFree_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74866, '<Root><Row Id="1" FOth="n1" Tail="t" FInt="5"></Row><Row Id="2" FOth="n1" Tail="t" FInt="5"></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrTextFree_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74866, '<Root><Row Id="1" FOth="n1" Tail="t" FInt="5"></Row><Row Id="2" FOth="n1" Tail="t" FInt="5"></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FOth=n1; 2 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, BI 1::0:n1, T.Insert 1, AI 1::0:n1, Init, A.FOth n1, BI 2::0:n1, T.Insert 2, AI 2::0:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrTextFree_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74866, '<Root><Row Id="1" FOth="n1" Tail="t" FInt="5"></Row><Row Id="2" FOth="n1" Tail="t" FInt="5"></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeafFree_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74867, '<Root><Row Id="1" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeafFree_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74867, '<Root><Row Id="1" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 4, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeafFree_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74867, '<Root><Row Id="1" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 5, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailAttrLeafFree_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74867, '<Root><Row Id="1" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row><Row Id="2" FOth="n1"><Tail>t</Tail><FInt>5</FInt></Row></Root>', 9, 'FOth'));
        Observer.Expect('import', 'ok ## 1 FInt=5 FOth=n1; 2 FInt=5 FOth=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 1::5:n1, T.Insert 1, AI 1::5:n1, Init, A.FOth n1, A.Tail t, A.FInt 5, V.FInt 5/5 FTxt /, BI 2::5:n1, T.Insert 2, AI 2::5:n1, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailFoot_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74868, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Foot Note="x">f</Foot></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, A.Note x, A.Foot f, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailFoot_Field_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74868, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Foot Note="x">f</Foot></Root>', 4, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, A.Note x, A.Foot f, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailFoot_Field_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74868, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Foot Note="x">f</Foot></Root>', 5, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, A.Note x, A.Foot f, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TailFoot_Field_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74868, '<Root><Row><Id>1</Id><FTxt>n1</FTxt></Row><Foot Note="x">f</Foot></Root>', 9, 'FTxt'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, BI 1:n1:0:, T.Insert 1, AI 1:n1:0:, A.Note x, A.Foot f, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/0 ; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, K.BI 1/0:, T.KidInsert 1/0, K.AI 1/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/0 ; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, K.BI 1/0:, T.KidInsert 1/0, K.AI 1/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/0 ; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, K.BI 1/0:, T.KidInsert 1/0, K.AI 1/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Empty_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/0 ; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, K.BI 1/0:, T.KidInsert 1/0, K.AI 1/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 0 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, BI 0::0:, T.Insert 0, AI 0::0:, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 0:n1:5:, T.Modify 0, AM 0:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 0 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, BI 0::0:, T.Insert 0, AI 0::0:, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 0:n1:5:, T.Modify 0, AM 0:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 0 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, BI 0::0:, T.Insert 0, AI 0::0:, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 0:n1:5:, T.Modify 0, AM 0:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 0; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 0::0:, T.Insert 0, AI 0::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_EmptyNoKey_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 0 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, BI 0::0:, T.Insert 0, AI 0::0:, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 0:n1:5:, T.Modify 0, AM 0:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_Filled_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 1/1 k1; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, K.Init, A.KTxt k1, V.KTxt k1, K.BI 1/1:k1, T.KidInsert 1/1, K.AI 1/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BM 1:n1:5:, T.Modify 1, AM 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_LinkedKid_None_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74869, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Empty_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/0 ; ## Init, A.Head h, K.Init, K.BI 0/0:, T.KidInsert 0/0, K.AI 0/0:, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/1 k1; ## Init, A.Head h, K.Init, A.KTxt k1, V.KTxt k1, K.BI 0/1:k1, T.KidInsert 0/1, K.AI 0/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/1 k1; ## Init, A.Head h, K.Init, A.KTxt k1, V.KTxt k1, K.BI 0/1:k1, T.KidInsert 0/1, K.AI 0/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/1 k1; ## Init, A.Head h, K.Init, A.KTxt k1, V.KTxt k1, K.BI 0/1:k1, T.KidInsert 0/1, K.AI 0/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_Filled_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><Kid><Line>1</Line><KTxt>k1</KTxt></Kid><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; kid 0/1 k1; ## Init, A.Head h, K.Init, A.KTxt k1, V.KTxt k1, K.BI 0/1:k1, T.KidInsert 0/1, K.AI 0/1:k1, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Init_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Init_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Init'));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Init_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Init'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Head_Skip()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 4, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Head_Break()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 5, 'Head'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_UnlinkedKid_None_Head_BreakUnbound()
    begin
        Initialize();
        Observer.Observe('import', Import(74870, '<Root><Row><Id>1</Id><Head>h</Head><FTxt>n1</FTxt><FInt>5</FInt></Row></Root>', 9, 'Head'));
        Observer.Expect('import', 'ok ## 1 FTxt=n1 FInt=5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Head h, A.FTxt n1, V.FTxt n1/n1 FInt 0/0 FOth /, A.FInt 5, V.FInt 5/5 FTxt n1/n1, BI 1:n1:5:, T.Insert 1, AI 1:n1:5:, ');
        Observer.Verify();
    end;

}

codeunit 74834 "XP AFS Blank Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        FixtureCleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
    begin
        FixtureCleanup.Initialize();
        Kid.DeleteAll();
        Row.DeleteAll();
        Row.Id := 9;
        Row.FTxt := 's';
        Row.FInt := 9;
        Row.FOth := 'st';
        Row.Insert();
        Commit();
    end;

    local procedure Rows() Result: Text
    var
        Row: Record "XP AFS Row";
        Kid: Record "XP AFS Kid";
        RecRef: RecordRef;
        i: Integer;
    begin
        if Row.FindSet() then
            repeat
                RecRef.GetTable(Row);
                Result += Format(Row.Id);
                for i := 2 to 19 do
                    if not (Format(RecRef.Field(i).Value, 0, 9) in ['', '0', 'false', 'P0DT0H0M0.0S', '{00000000-0000-0000-0000-000000000000}']) then
                        Result += ' ' + RecRef.Field(i).Name + '=' + Format(RecRef.Field(i).Value, 0, 9);
                Result += '; ';
            until Row.Next() = 0;
        if Kid.FindSet() then
            repeat
                Result += 'kid ' + Format(Kid.Parent) + '/' + Format(Kid.Line) + ' ' + Kid.KTxt + '; ';
            until Kid.Next() = 0;
    end;

    // One import: outcome ## committed rows ## trace. Row 9 stands in the table before every import.
    local procedure Import(Port: Integer; Doc: Text; Mode: Integer; NodeName: Text): Text
    var
        Log: Codeunit "XP AFS Log";
        Outcome: Text;
    begin
        Log.Reset(Port, Doc, Mode, NodeName);
        ClearLastError();
        if Codeunit.Run(Codeunit::"XP AFS Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error ' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## ' + Rows() + '## ' + Log.Get());
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTxt="n1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTxt n1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTxt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTxt=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTxt_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTxt="" /></Root>', 1, 'PTxt'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PCod="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PCod="c1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PCod=C1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PCod C1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PCod_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PCod=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PCod_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PCod="" /></Root>', 1, 'PCod'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PInt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PInt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PInt=1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PInt 1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PInt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PInt=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PInt_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PInt="" /></Root>', 1, 'PInt'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDec="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDec="1.5" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDec=1.5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDec 1.5, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDec_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDec=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDec_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDec="" /></Root>', 1, 'PDec'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBoo="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBoo="true" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PBoo=true; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBoo true, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBoo_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBoo=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBoo_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBoo="" /></Root>', 1, 'PBoo'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDat="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDat="2024-02-03" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDat=2024-02-03; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDat 2024-02-03, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDat_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDat=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDat_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDat="" /></Root>', 1, 'PDat'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_POpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" POpt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_POpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" POpt="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 POpt=1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.POpt 1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_POpt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" POpt=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_POpt_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" POpt="" /></Root>', 1, 'POpt'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PEnu="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PEnu="1" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PEnu=1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PEnu 1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PEnu_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PEnu=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PEnu_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PEnu="" /></Root>', 1, 'PEnu'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PGui="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PGui="{11111111-2222-3333-4444-555555555555}" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PGui={11111111-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PGui {11111111-2222-3333-4444-555555555555}, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PGui_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PGui=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PGui_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PGui="" /></Root>', 1, 'PGui'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBig="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBig="5000000000" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PBig=5000000000; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBig 5000000000, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBig_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBig=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PBig_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PBig="" /></Root>', 1, 'PBig'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDtm="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDtm="2024-02-03T04:05:06Z" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDtm=2024-02-03T04:05:06Z; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDtm 2024-02-03T04:05:06Z, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDtm_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDtm=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDtm_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDtm="" /></Root>', 1, 'PDtm'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTim="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTim="04:05:06" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTim=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PTim_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PTim="" /></Root>', 1, 'PTim'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDur="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDur="PT1M" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDur=P0DT0H1M0.0S; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDur P0DT0H1M0.0S, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDur_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDur=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDur_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDur="" /></Root>', 1, 'PDur'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDfo="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDfo="1D" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDfo=1D; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDfo 1D, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDfo_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDfo=" " /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFree_PDfo_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74871, '<Root><Row Id="1" PDfo="" /></Root>', 1, 'PDfo'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTxt></PTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTxt , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTxt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTxt>n1</PTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTxt=n1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTxt n1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTxt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTxt> </PTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTxt , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTxt_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTxt></PTxt></Row></Root>', 1, 'PTxt'));
        Observer.Expect('import', 'ok ## 1 PTxt=n2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTxt , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PCod></PCod></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PCod , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PCod_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PCod>c1</PCod></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PCod=C1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PCod C1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PCod_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PCod> </PCod></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PCod , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PCod_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PCod></PCod></Row></Root>', 1, 'PCod'));
        Observer.Expect('import', 'ok ## 1 PCod=C2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PCod , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PInt></PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PInt 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PInt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PInt>1</PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PInt=1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PInt 1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PInt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PInt> </PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PInt'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:int'' - The string '' '' is not a valid Int32 value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PInt_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PInt></PInt></Row></Root>', 1, 'PInt'));
        Observer.Expect('import', 'ok ## 1 PInt=7; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PInt 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDec></PDec></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDec 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDec_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDec>1.5</PDec></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDec=1.5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDec 1.5, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDec_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDec> </PDec></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PDec'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:decimal'' - The string '' '' is not a valid Decimal value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDec_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDec></PDec></Row></Root>', 1, 'PDec'));
        Observer.Expect('import', 'ok ## 1 PDec=2.5; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDec 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBoo></PBoo></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBoo false, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBoo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBoo>true</PBoo></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PBoo=true; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBoo true, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBoo_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBoo> </PBoo></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PBoo'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:boolean'' - The string '' '' is not a valid Boolean value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBoo_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBoo></PBoo></Row></Root>', 1, 'PBoo'));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBoo false, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDat></PDat></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDat , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDat_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDat>2024-02-03</PDat></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDat=2024-02-03; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDat 2024-02-03, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDat_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDat> </PDat></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PDat'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:date'' - The string '' '' is not a valid Date value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDat_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDat></PDat></Row></Root>', 1, 'PDat'));
        Observer.Expect('import', 'ok ## 1 PDat=2024-05-06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDat , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_POpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><POpt></POpt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.POpt 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_POpt_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><POpt>1</POpt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 POpt=1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.POpt 1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_POpt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><POpt> </POpt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.POpt 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_POpt_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><POpt></POpt></Row></Root>', 1, 'POpt'));
        Observer.Expect('import', 'ok ## 1 POpt=2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.POpt 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PEnu></PEnu></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PEnu 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PEnu_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PEnu>1</PEnu></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PEnu=1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PEnu 1, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PEnu_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PEnu> </PEnu></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PEnu 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PEnu_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PEnu></PEnu></Row></Root>', 1, 'PEnu'));
        Observer.Expect('import', 'ok ## 1 PEnu=2; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PEnu 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PGui></PGui></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PGui {00000000-0000-0000-0000-000000000000}, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PGui_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PGui>{11111111-2222-3333-4444-555555555555}</PGui></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PGui={11111111-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PGui {11111111-2222-3333-4444-555555555555}, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PGui_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PGui> </PGui></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|InvalidGuidFormat ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PGui_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PGui></PGui></Row></Root>', 1, 'PGui'));
        Observer.Expect('import', 'ok ## 1 PGui={99999999-2222-3333-4444-555555555555}; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PGui {00000000-0000-0000-0000-000000000000}, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBig></PBig></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBig 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBig_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBig>5000000000</PBig></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PBig=5000000000; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBig 5000000000, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBig_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBig> </PBig></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PBig'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:long'' - The string '' '' is not a valid Int64 value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PBig_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PBig></PBig></Row></Root>', 1, 'PBig'));
        Observer.Expect('import', 'ok ## 1 PBig=6000000000; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PBig 0, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDtm></PDtm></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDtm , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDtm_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDtm>2024-02-03T04:05:06Z</PDtm></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDtm=2024-02-03T04:05:06Z; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDtm 2024-02-03T04:05:06Z, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDtm_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDtm> </PDtm></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PDtm'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:dateTime'' - The string '' '' is not a valid DateTime value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDtm_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDtm></PDtm></Row></Root>', 1, 'PDtm'));
        Observer.Expect('import', 'ok ## 1 PDtm=2024-05-06T01:02:03Z; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDtm , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTim></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTim>04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTim> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PTim_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PTim></PTim></Row></Root>', 1, 'PTim'));
        Observer.Expect('import', 'ok ## 1 PTim=01:02:03; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDur></PDur></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDur P0DT0H0M0.0S, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDur_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDur>PT1M</PDur></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDur=P0DT0H1M0.0S; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDur P0DT0H1M0.0S, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDur_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDur> </PDur></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PDur'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:duration'' - The string '''' is not a valid Duration value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDur_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDur></PDur></Row></Root>', 1, 'PDur'));
        Observer.Expect('import', 'ok ## 1 PDur=P0DT0H0M2.0S; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDur P0DT0H0M0.0S, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDfo></PDfo></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDfo , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDfo_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDfo>1D</PDfo></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PDfo=1D; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDfo 1D, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDfo_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDfo> </PDfo></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDfo , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_EFree_PDfo_Blank_SetsOwn()
    begin
        Initialize();
        Observer.Observe('import', Import(74872, '<Root><Row><Id>1</Id><PDfo></PDfo></Row></Root>', 1, 'PDfo'));
        Observer.Expect('import', 'ok ## 1 PDfo=2D; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PDfo , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PCod="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PInt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PDec="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PBoo="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PDat="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_POpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" POpt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PEnu="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PGui="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PBig="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PDtm="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PTim="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PDur="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeTemp_PDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74873, '<Root><Row Id="1" PDfo="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PTxt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PTxt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PCod_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PCod="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PInt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PInt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PDec_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PDec="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PBoo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PBoo="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PDat_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PDat="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_POpt_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" POpt="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PEnu_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PEnu="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PGui_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PGui="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PBig_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PBig="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PDtm_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PDtm="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PTim_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PTim="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PDur_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PDur="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_AFreeLegacy_PDfo_Blank()
    begin
        Initialize();
        Observer.Observe('import', Import(74874, '<Root><Row Id="1" PDfo="" /></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 00:00:00, V.FTim 00:00:00/00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 00:00:00, V.FTim 00:00:00/00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim>  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim>  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim>&#9;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''\t'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim>&#9;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''\t'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim>&#10;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''\n'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim>&#10;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''\n'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim>04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_FTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><FTim> 04:05:06 </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXml_PTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74875, '<Root><Row><Id>1</Id><PTim> 04:05:06 </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u"></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u"></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u" /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u" /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u"> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u"> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u">  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u">  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u">&#9;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u">&#9;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u">&#10;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u">&#10;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u">04:05:06</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u">04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_FTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><FTim Unit="u"> 04:05:06 </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlAttr_PTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74876, '<Root><Row><Id>1</Id><PTim Unit2="u"> 04:05:06 </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 00:00:00, V.FTim 00:00:00/00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 00:00:00, V.FTim 00:00:00/00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim>  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim>  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim>&#9;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''\t'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim>&#9;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''\t'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim>&#10;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''\n'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim>&#10;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''\n'' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim>04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_FTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><FTim> 04:05:06 </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeep_PTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74877, '<Root><Row><Id>1</Id><PTim> 04:05:06 </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u"></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u"></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u" /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u" /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u"> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u"> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u">  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u">  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u">&#9;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u">&#9;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u">&#10;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u">&#10;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u">04:05:06</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u">04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_FTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><FTim Unit="u"> 04:05:06 </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepAttr_PTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74878, '<Root><Row><Id>1</Id><PTim Unit2="u"> 04:05:06 </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim>  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim>  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim>&#9;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim>&#9;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim>&#10;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim>&#10;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim>04:05:06</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim>04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_FTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><FTim> 04:05:06 </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacy_PTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74879, '<Root><Row><Id>1</Id><PTim> 04:05:06 </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u"></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u"></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u" /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u" /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u"> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u"> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u">  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u">  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u">&#9;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_Tab()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u">&#9;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u">&#10;</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim , V.FTim /, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_LineFeed()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u">&#10;</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim , BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u">04:05:06</FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_Value()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u">04:05:06</PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_FTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><FTim Unit="u"> 04:05:06 </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit u, A.FTim 04:05:06, V.FTim 04:05:06/04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeLegacyAttr_PTim_ValueInSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74880, '<Root><Row><Id>1</Id><PTim Unit2="u"> 04:05:06 </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=04:05:06; 9 FTxt=s FInt=9 FOth=st; ## Init, A.Unit2 u, A.PTim 04:05:06, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_FTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><FTim></FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTim 00:00:00/00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTim_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTim></PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PInt_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PInt></PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PDat_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PDat></PDat></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PCod_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PCod></PCod></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTxt_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTxt></PTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PBoo_Empty()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PBoo></PBoo></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_FTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><FTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 FTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, V.FTim 00:00:00/00:00:00, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTim_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTim /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1 PTim=00:00:00; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PInt_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PInt /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PDat_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PDat /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PCod_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PCod /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTxt_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTxt /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PBoo_SelfClosing()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PBoo /></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_FTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><FTim> </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTim_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTim> </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PInt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PInt> </PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PInt'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:int'' - The string '' '' is not a valid Int32 value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PDat_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PDat> </PDat></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PDat'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:date'' - The string '' '' is not a valid Date value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PCod_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PCod> </PCod></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTxt_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTxt> </PTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PBoo_Space()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PBoo> </PBoo></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PBoo'' element is invalid - The value '' '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:boolean'' - The string '' '' is not a valid Boolean value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_FTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><FTim>  </FTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''FTim'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTim_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTim>  </PTim></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PTim'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:time'' - The string '' '' is not a valid Time value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PInt_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PInt>  </PInt></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PInt'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:int'' - The string '' '' is not a valid Int32 value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PDat_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PDat>  </PDat></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PDat'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:date'' - The string '' '' is not a valid Date value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PCod_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PCod>  </PCod></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PTxt_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PTxt>  </PTxt></Row></Root>', 0, ''));
        Observer.Expect('import', 'ok ## 1; 9 FTxt=s FInt=9 FOth=st; ## Init, BI 1::0:, T.Insert 1, AI 1::0:, ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_AssignShapes_TimeXmlKeepPlain_PBoo_TwoSpaces()
    begin
        Initialize();
        Observer.Observe('import', Import(74881, '<Root><Row><Id>1</Id><PBoo>  </PBoo></Row></Root>', 0, ''));
        Observer.Expect('import', 'error Imported XML cannot validate with the schema: The ''PBoo'' element is invalid - The value ''  '' is invalid according to its datatype ''http://www.w3.org/2001/XMLSchema:boolean'' - The string '' '' is not a valid Boolean value.|XmlPortInvalidXml ## 9 FTxt=s FInt=9 FOth=st; ## Init, ');
        Observer.Verify();
    end;

}

