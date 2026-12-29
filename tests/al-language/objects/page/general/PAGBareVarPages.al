// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: SH Trace (codeunit 53001), ALT Status (enum 60009)
// Objects of the PageControl_BareName_* tests in codeunit 75153 "PCV VarField Tests" (PCVVarFieldLog.Codeunit.al; al-runner issue 7397):
//   pages whose controls name a field of the source table and a page variable at once, for each page type and container, over a stored and a
//   temporary source table, with 15 pairs of a field type and a variable type; and two pages over a table of the Base Application.
// Facts: see the header of PCVVarFieldLog.Codeunit.al.
// local object: each page is the shape under test, and its table's field names are also page variable names
// BC versions: 27, 28, 29

#pragma warning disable AL0604
table 66077 "PAG BareVar Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Amount; Decimal) { Caption = 'Row Amount Cap'; }
        field(3; Description; Text[50]) { Caption = 'Row Desc Cap'; }
        field(4; "Unit Code"; Code[10]) { Caption = 'Row Unit Cap'; }
        field(5; Qty; Integer) { Caption = 'Row Qty Cap'; }
        field(6; "Line Count"; Integer) { Caption = 'Row Count Cap'; }
        field(7; Active; Boolean) { Caption = 'Row Active Cap'; }
        field(8; "Due Date"; Date) { Caption = 'Row Date Cap'; }
        field(9; "Due Time"; Time) { Caption = 'Row Time Cap'; }
        field(10; "Changed At"; DateTime) { Caption = 'Row Changed Cap'; }
        field(11; "Big No."; BigInteger) { Caption = 'Row Big Cap'; }
        field(12; "Ref Id"; Guid) { Caption = 'Row Ref Cap'; }
        field(13; Kind; Option) { Caption = 'Row Kind Cap'; OptionMembers = Blank,Small,Large; }
        field(14; Status; Enum "ALT Status") { Caption = 'Row Status Cap'; }
        field(15; Rate; Decimal) { Caption = 'Row Rate Cap'; }
        field(16; Total; Decimal)
        {
            Caption = 'Row Total Cap';
            FieldClass = FlowField;
            CalcFormula = sum("PAG BareVar Row".Amount);
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    procedure InsertSample()
    begin
        Rec.Init();
        Rec."No." := 'R1';
        Rec.Amount := 100;
        Rec.Description := 'rec desc';
        Rec."Unit Code" := 'RECU';
        Rec.Qty := 5;
        Rec."Line Count" := 7;
        Rec.Active := true;
        Rec."Due Date" := 20260102D;
        Rec."Due Time" := 030405T;
        Rec."Changed At" := CreateDateTime(20260102D, 030400T);
        Rec."Big No." := 5000000000L;
        Rec."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        Rec.Kind := Rec.Kind::Large;
        Rec.Status := Rec.Status::Draft;
        Rec.Rate := 1.5;
        Rec.Insert();
    end;

    procedure AsText(): Text
    begin
        exit(Format(Rec.Amount) + '|' + Rec.Description + '|' + Rec."Unit Code" + '|' + Format(Rec.Qty) + '|' + Format(Rec."Line Count") + '|' +
            Format(Rec.Active) + '|' + Format(Rec."Due Date") + '|' + Format(Rec."Due Time") + '|' + Format(Rec."Changed At") + '|' +
            Format(Rec."Big No.") + '|' + Format(Rec."Ref Id") + '|' + Format(Rec.Kind) + '|' + Format(Rec.Status) + '|' + Format(Rec.Rate));
    end;
}

tableextension 66078 "PAG BareVar Row Ext" extends "PAG BareVar Row"
{
    fields
    {
        field(66078; "Ext Amount"; Decimal) { Caption = 'Ext Amount Cap'; InitValue = 3; }
    }
}

page 66079 "PAG BareVar Card Area"
{
    PageType = Card;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(AmountCtl; Amount)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                end;
            }
            field(DescCtl; Description) { }
            field(UnitCtl; "Unit Code") { }
            field(QtyCtl; Qty)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                end;
            }
            field(LineCountCtl; "Line Count") { }
            field(ActiveCtl; Active) { }
            field(DueDateCtl; "Due Date") { }
            field(DueTimeCtl; "Due Time") { }
            field(ChangedCtl; "Changed At") { }
            field(BigNoCtl; "Big No.") { }
            field(RefIdCtl; "Ref Id") { }
            field(KindCtl; Kind) { }
            field(StatusCtl; Status) { }
            field(RateCtl; Rate) { }
            field(TotalCtl; Total) { }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66080 "PAG BareVar Card Area Temp"
{
    PageType = Card;
    SourceTable = "PAG BareVar Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(AmountCtl; Amount)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                end;
            }
            field(DescCtl; Description) { }
            field(UnitCtl; "Unit Code") { }
            field(QtyCtl; Qty)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                end;
            }
            field(LineCountCtl; "Line Count") { }
            field(ActiveCtl; Active) { }
            field(DueDateCtl; "Due Date") { }
            field(DueTimeCtl; "Due Time") { }
            field(ChangedCtl; "Changed At") { }
            field(BigNoCtl; "Big No.") { }
            field(RefIdCtl; "Ref Id") { }
            field(KindCtl; Kind) { }
            field(StatusCtl; Status) { }
            field(RateCtl; Rate) { }
            field(TotalCtl; Total) { }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnOpenPage()
    begin
        Rec.InsertSample();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66081 "PAG BareVar Card Group"
{
    PageType = Card;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66082 "PAG BareVar Card Group Temp"
{
    PageType = Card;
    SourceTable = "PAG BareVar Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnOpenPage()
    begin
        Rec.InsertSample();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66083 "PAG BareVar Card Nested"
{
    PageType = Card;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Outer)
            {
                group(Inner)
                {
                    field(AmountCtl; Amount)
                    {
                        trigger OnValidate()
                        begin
                            Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                        end;
                    }
                    field(DescCtl; Description) { }
                    field(UnitCtl; "Unit Code") { }
                    field(QtyCtl; Qty)
                    {
                        trigger OnValidate()
                        begin
                            Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                        end;
                    }
                    field(LineCountCtl; "Line Count") { }
                    field(ActiveCtl; Active) { }
                    field(DueDateCtl; "Due Date") { }
                    field(DueTimeCtl; "Due Time") { }
                    field(ChangedCtl; "Changed At") { }
                    field(BigNoCtl; "Big No.") { }
                    field(RefIdCtl; "Ref Id") { }
                    field(KindCtl; Kind) { }
                    field(StatusCtl; Status) { }
                    field(RateCtl; Rate) { }
                    field(TotalCtl; Total) { }
                }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66084 "PAG BareVar Nav Area"
{
    PageType = NavigatePage;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(AmountCtl; Amount)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                end;
            }
            field(DescCtl; Description) { }
            field(UnitCtl; "Unit Code") { }
            field(QtyCtl; Qty)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                end;
            }
            field(LineCountCtl; "Line Count") { }
            field(ActiveCtl; Active) { }
            field(DueDateCtl; "Due Date") { }
            field(DueTimeCtl; "Due Time") { }
            field(ChangedCtl; "Changed At") { }
            field(BigNoCtl; "Big No.") { }
            field(RefIdCtl; "Ref Id") { }
            field(KindCtl; Kind) { }
            field(StatusCtl; Status) { }
            field(RateCtl; Rate) { }
            field(TotalCtl; Total) { }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66085 "PAG BareVar Nav Area Temp"
{
    PageType = NavigatePage;
    SourceTable = "PAG BareVar Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(AmountCtl; Amount)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                end;
            }
            field(DescCtl; Description) { }
            field(UnitCtl; "Unit Code") { }
            field(QtyCtl; Qty)
            {
                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                end;
            }
            field(LineCountCtl; "Line Count") { }
            field(ActiveCtl; Active) { }
            field(DueDateCtl; "Due Date") { }
            field(DueTimeCtl; "Due Time") { }
            field(ChangedCtl; "Changed At") { }
            field(BigNoCtl; "Big No.") { }
            field(RefIdCtl; "Ref Id") { }
            field(KindCtl; Kind) { }
            field(StatusCtl; Status) { }
            field(RateCtl; Rate) { }
            field(TotalCtl; Total) { }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnOpenPage()
    begin
        Rec.InsertSample();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66086 "PAG BareVar Nav Group"
{
    PageType = NavigatePage;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66087 "PAG BareVar Nav Group Temp"
{
    PageType = NavigatePage;
    SourceTable = "PAG BareVar Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnOpenPage()
    begin
        Rec.InsertSample();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66088 "PAG BareVar Doc Group"
{
    PageType = Document;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66089 "PAG BareVar No Type Group"
{
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66090 "PAG BareVar List Rep"
{
    PageType = List;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66091 "PAG BareVar List Rep Temp"
{
    PageType = List;
    SourceTable = "PAG BareVar Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(AmountCtl; Amount)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                    end;
                }
                field(DescCtl; Description) { }
                field(UnitCtl; "Unit Code") { }
                field(QtyCtl; Qty)
                {
                    trigger OnValidate()
                    begin
                        Trace.Add('V ' + Format(Qty) + '/' + Format(Rec.Qty));
                    end;
                }
                field(LineCountCtl; "Line Count") { }
                field(ActiveCtl; Active) { }
                field(DueDateCtl; "Due Date") { }
                field(DueTimeCtl; "Due Time") { }
                field(ChangedCtl; "Changed At") { }
                field(BigNoCtl; "Big No.") { }
                field(RefIdCtl; "Ref Id") { }
                field(KindCtl; Kind) { }
                field(StatusCtl; Status) { }
                field(RateCtl; Rate) { }
                field(TotalCtl; Total) { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];
        "Line Count": Integer;
        Active: Boolean;
        "Due Date": Date;
        "Due Time": Time;
        "Changed At": DateTime;
        "Big No.": BigInteger;
        "Ref Id": Guid;
        Kind: Option Blank,Small,Large;
        Status: Enum "ALT Status";
        Rate: Text[30];
        Total: Decimal;

    trigger OnOpenPage()
    begin
        Rec.InsertSample();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.AsText());
    end;
}

page 66092 "PAG BareVar Reported"
{
    PageType = NavigatePage;
    SourceTable = "PAG BareVar Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Amount; Amount)
            {
                CaptionClass = GetAmountCaption();

                trigger OnValidate()
                begin
                    Trace.Add('V ' + Format(Amount) + '/' + Format(Rec.Amount));
                end;
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Amount: Decimal;

    trigger OnOpenPage()
    begin
        Rec.InsertSample();
    end;

    local procedure GetAmountCaption(): Text
    begin
        exit('2,0,' + Rec.FieldCaption(Amount));
    end;
}

page 66093 "PAG BareVar Kinds"
{
    PageType = Card;
    SourceTable = "PAG BareVar Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(AmountCtl; Amount) { }
                field(DescCtl; Description) { }
                field(CountCtl; "Line Count") { }
                field(ExtAmountCtl; "Ext Amount") { }
            }
        }
    }

    protected var
        Amount: Decimal;

    var
        Description: Label 'label text';
        "Line Count": array[2] of Integer;
        "Ext Amount": Decimal;
}

pageextension 66094 "PAG BareVar Kinds Ext" extends "PAG BareVar Kinds"
{
    layout
    {
        addlast(General)
        {
            field(ExtUnitCtl; "Unit Code") { ApplicationArea = All; }
            field(ExtBaseAmountCtl; Amount) { ApplicationArea = All; }
        }
    }

    var
        "Unit Code": Code[10];
}
page 66095 "PAG BareVar App Wizard"
{
    PageType = NavigatePage;
    SourceTable = "Payment Terms";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(DescCtl; Description) { }
            field(DiscountCtl; "Discount %") { }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Description: Text[100];
        "Discount %": Decimal;

    trigger OnOpenPage()
    begin
        Rec.Code := 'R1';
        Rec.Description := 'rec desc';
        Rec."Discount %" := 5;
        Rec.Insert();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.Description + '/' + Format(Rec."Discount %"));
    end;
}

page 66096 "PAG BareVar App Group"
{
    PageType = Card;
    SourceTable = "Payment Terms";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DescCtl; Description) { }
                field(DiscountCtl; "Discount %") { }
            }
        }
    }

    var
        Trace: Codeunit "SH Trace";
        Description: Text[100];
        "Discount %": Decimal;

    trigger OnOpenPage()
    begin
        Rec.Code := 'R1';
        Rec.Description := 'rec desc';
        Rec."Discount %" := 5;
        Rec.Insert();
    end;

    trigger OnClosePage()
    begin
        Trace.Add('close ' + Rec.Description + '/' + Format(Rec."Discount %"));
    end;
}
#pragma warning restore AL0604
