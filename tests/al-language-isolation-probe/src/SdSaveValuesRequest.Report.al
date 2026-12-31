namespace ALLanguage.IsolationProbe;

using System.Utilities;

// Request pages with SaveValues = true for the cells of SdSaveValuesRequest.Codeunit.al (AL Runner issue
// 12637): every variable type, record fields and a report extension's variables. One report per route,
// so that no route writes the saved values of another one.

enum 57917 "LT SD SVR Kind"
{
    value(0; Alpha) { }
    value(1; Beta) { }
}

table 57917 "LT SD SVR Setup"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; Tx; Text[50]) { }
        field(3; Nu; Integer) { }
        field(4; Da; Date) { }
        field(5; Cd; Code[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// Every variable type, opened by Report.Run.
report 57917 "LT SD SVR Types"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(CdC; Cd) { ApplicationArea = All; }
                field(NuC; Nu) { ApplicationArea = All; }
                field(BiC; Bi) { ApplicationArea = All; }
                field(DeC; De) { ApplicationArea = All; }
                field(BoC; Bo) { ApplicationArea = All; }
                field(DaC; Da) { ApplicationArea = All; }
                field(TiC; Ti) { ApplicationArea = All; }
                field(DtC; Dt) { ApplicationArea = All; }
                field(DuC; Du) { ApplicationArea = All; }
                field(GuC; Gu) { ApplicationArea = All; }
                field(DfC; Df) { ApplicationArea = All; }
                field(OpC; Op) { ApplicationArea = All; }
                field(EnC; En) { ApplicationArea = All; }
            }
        }
    }

    var
        Cd: Code[10];
        Nu: Integer;
        Bi: BigInteger;
        De: Decimal;
        Bo: Boolean;
        Da: Date;
        Ti: Time;
        Dt: DateTime;
        Du: Duration;
        Gu: Guid;
        Df: DateFormula;
        Op: Option Alpha,Beta;
        En: Enum "LT SD SVR Kind";
}

// Every variable type, opened by the static Report.RunModal.
report 57918 "LT SD SVR Types Modal"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(CdC; Cd) { ApplicationArea = All; }
                field(NuC; Nu) { ApplicationArea = All; }
                field(BiC; Bi) { ApplicationArea = All; }
                field(DeC; De) { ApplicationArea = All; }
                field(BoC; Bo) { ApplicationArea = All; }
                field(DaC; Da) { ApplicationArea = All; }
                field(TiC; Ti) { ApplicationArea = All; }
                field(DtC; Dt) { ApplicationArea = All; }
                field(DuC; Du) { ApplicationArea = All; }
                field(GuC; Gu) { ApplicationArea = All; }
                field(DfC; Df) { ApplicationArea = All; }
                field(OpC; Op) { ApplicationArea = All; }
                field(EnC; En) { ApplicationArea = All; }
            }
        }
    }

    var
        Cd: Code[10];
        Nu: Integer;
        Bi: BigInteger;
        De: Decimal;
        Bo: Boolean;
        Da: Date;
        Ti: Time;
        Dt: DateTime;
        Du: Duration;
        Gu: Guid;
        Df: DateFormula;
        Op: Option Alpha,Beta;
        En: Enum "LT SD SVR Kind";
}

// Record fields, opened by the static Report.RunModal.
report 57919 "LT SD SVR Fields Modal"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Setup.Tx) { ApplicationArea = All; }
                field(NuC; Setup.Nu) { ApplicationArea = All; }
                field(DaC; Setup.Da) { ApplicationArea = All; }
                field(CdC; Setup.Cd) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
}

// Two non-Text variables, opened through a report variable.
report 57920 "LT SD SVR Var"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(DeC; De) { ApplicationArea = All; }
                field(DaC; Da) { ApplicationArea = All; }
            }
        }
    }

    var
        De: Decimal;
        Da: Date;
}

// The base of the report extension: one Text variable of its own.
report 57921 "LT SD SVR Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                group(General)
                {
                    field(OwnC; Own) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        Own: Text[50];
}

reportextension 57917 "LT SD SVR Base Ext" extends "LT SD SVR Base"
{
    requestpage
    {
        layout
        {
            addlast(General)
            {
                field(XTxC; XTx) { ApplicationArea = All; }
                field(XNuC; XNu) { ApplicationArea = All; }
                field(XBoC; XBo) { ApplicationArea = All; }
                field(XEnC; XEn) { ApplicationArea = All; }
            }
        }
    }

    var
        XTx: Text[50];
        XNu: Integer;
        XBo: Boolean;
        XEn: Enum "LT SD SVR Kind";
}
