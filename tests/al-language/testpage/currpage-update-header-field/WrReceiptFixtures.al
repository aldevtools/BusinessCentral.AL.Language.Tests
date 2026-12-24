// Fixtures of WrReceiptTests.al (al-runner issue 6924). local object: each page shape is what its cells measure.

table 64373 "LT WR2 Line"
{
    fields
    {
        field(1; "Document No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(4; "No."; Code[20]) { }
        field(5; "Planned Receipt Date"; Date) { }
        field(6; Tag; Code[10]) { }
        field(7; Amount; Decimal) { }
    }
    keys { key(PK; "Document No.", "Line No.") { Clustered = true; } }
}
table 64374 "LT WR2 Other"
{
    fields { field(1; "Entry No."; Integer) { } }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}
// singleinstance-shared-on-purpose: the pages and every test codeunit of WrReceiptTests.al share this log; each test empties it with Take() before it reads, so no state is carried.
codeunit 64378 "LT WR2 Log"
{
    SingleInstance = true;
    var
        Buffer: Text;
    procedure Add(Token: Text)
    begin
        if Buffer <> '' then
            Buffer += ' ';
        Buffer += Token;
    end;
    procedure Take() Result: Text
    begin
        Result := Buffer;
        Buffer := '';
    end;
}

page 64372 "LT WR2 Card"
{
    PageType = Card;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

page 64373 "LT WR2 ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

page 64374 "LT WR2 WsIns"
{
    PageType = Worksheet;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

page 64375 "LT WR2 ListIns"
{
    PageType = List;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

page 64376 "LT WR2 ExtTwo"
{
    PageType = Worksheet;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

pageextension 64370 "LT WR2 ExtTwo A" extends "LT WR2 ExtTwo"
{
    actions { addlast(Processing) { action(ExtAct1) { ApplicationArea = All; } } }
}

pageextension 64371 "LT WR2 ExtTwo B" extends "LT WR2 ExtTwo"
{
    actions { addlast(Processing) { action(ExtAct2) { ApplicationArea = All; } } }
}

page 64379 "LT WR2 H2"
{
    PageType = Worksheet;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(BoundTag; Rec."No.") { ApplicationArea = All;
                    trigger OnValidate() begin OrderNo := 'P2'; SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(RepVarFld; RepVar) { ApplicationArea = All;
                    trigger OnValidate() begin OrderNo := RepVar; SetFilters(); end; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

page 64380 "LT WR2 Base"
{
    PageType = Worksheet;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OrderNoFld; OrderNo) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
                field(PlannedDateFld; PlannedDate) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; }
            }
            repeater(Lines)
            {
                field(SelFld; LineSelected) { ApplicationArea = All; Editable = true;
                    trigger OnValidate() begin Log.Add('v:' + Rec.Tag); end; }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAllAction) { ApplicationArea = All; trigger OnAction() begin SelectAll(); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        OrderNo: Code[20];
        PlannedDate: Date;
        RepVar: Code[20];
        LineSelected: Boolean;
        Mode: Text;
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
    procedure SetLinesToDisplay(var TempLine: Record "LT WR2 Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;
    local procedure SelectAll()
    var
        TempLine: Record "LT WR2 Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;
    local procedure SetFilters()
    var
        Other: Record "LT WR2 Line" temporary;
        Real: Record "LT WR2 Other";
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange("Document No.");
        Rec.SetRange("Planned Receipt Date");
        if OrderNo <> '' then
            Rec.SetRange("Document No.", OrderNo);
        if PlannedDate <> 0D then
            Rec.SetRange("Planned Receipt Date", 0D, PlannedDate);
        Other.Copy(Rec, true);
        Other.Reset();
        case Mode of
            'insother':
                begin
                    Other.Init();
                    Other."Document No." := 'P2';
                    Other."Line No." := 5000;
                    Other.Tag := 'B0';
                    Other.Insert();
                end;
            'delother':
                if Other.Get('P2', 30000) then
                    Other.Delete();
            'delfirst':
                if Other.Get('P2', 10000) then
                    Other.Delete();
            'delcur':
                Rec.Delete();
            'modother':
                if Other.Get('P2', 10000) then begin
                    Other.Tag := 'M1';
                    Other.Modify();
                end;
            'findlast':
                if Rec.FindLast() then;
            'findfirst':
                if Rec.FindFirst() then;
            'next':
                if Rec.Next() = 0 then;
            'assign':
                Rec."No." := 'Z9';
            'modcur':
                begin
                    Rec."No." := 'Z9';
                    Rec.Modify();
                end;
            'real':
                begin
                    if Real.FindLast() then;
                    Real."Entry No." += 1;
                    Real.Insert();
                end;
            'commit':
                Commit();
            'error':
                Error('boom');
            'errorafter':
                ;
        end;
        CurrPage.Update(false);
        if Mode = 'errorafter' then
            Error('boom');
        Log.Add(']' + Rec.Tag);
    end;
}

page 64381 "LT WR2 SQ"
{
    PageType = List;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(FiltFld; Filt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('[' + Rec.Tag);
                        Rec.SetRange("No.");
                        if Filt <> '' then
                            Rec.SetRange("No.", Filt);
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                        Log.Add(']' + Rec.Tag);
                    end;
                }
            }
            repeater(Lines)
            {
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(AmountBZ; Rec.Amount) { ApplicationArea = All; BlankZero = true; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); end; }
            action(Upd) { ApplicationArea = All; trigger OnAction() begin Log.Add('U'); CurrPage.Update(false); end; }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        Filt: Code[20];
        RO: Boolean;

}

page 64382 "LT WR2 SQ NOINS"
{
    PageType = List;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(FiltFld; Filt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('[' + Rec.Tag);
                        Rec.SetRange("No.");
                        if Filt <> '' then
                            Rec.SetRange("No.", Filt);
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                        Log.Add(']' + Rec.Tag);
                    end;
                }
            }
            repeater(Lines)
            {
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(AmountBZ; Rec.Amount) { ApplicationArea = All; BlankZero = true; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); end; }
            action(Upd) { ApplicationArea = All; trigger OnAction() begin Log.Add('U'); CurrPage.Update(false); end; }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        Filt: Code[20];
        RO: Boolean;

}

page 64383 "LT WR2 AGR"
{
    PageType = List;
    SourceTable = "LT WR2 Line";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(FiltFld; Filt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('[' + Rec.Tag);
                        Rec.SetRange("No.");
                        if Filt <> '' then
                            Rec.SetRange("No.", Filt);
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                        Log.Add(']' + Rec.Tag);
                    end;
                }
            }
            repeater(Lines)
            {
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(AmountBZ; Rec.Amount) { ApplicationArea = All; BlankZero = true; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Noop) { ApplicationArea = All; trigger OnAction() begin Log.Add('A'); end; }
            action(Upd) { ApplicationArea = All; trigger OnAction() begin Log.Add('U'); CurrPage.Update(false); end; }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
    end;
    var
        Log: Codeunit "LT WR2 Log";
        Filt: Code[20];
        RO: Boolean;

}
