// State and runner of the "XTN" ports. Tables: XTFWriteSupport.al.
codeunit 61945 "XTN State"
{
    SingleInstance = true;

    var
        PortName: Text;
        Who: Text;
        What: Text;
        Given: Text;
        Second: Text;
        Log: Text;
        Data: Text;
        RowId: Integer;
        Lines: Integer;
        Exports: Integer;
        Done: Boolean;
        Third: Boolean;

    procedure RunCell(NewPort: Text; NewWho: Text; NewWhat: Text; NewGiven: Text; NewSecond: Text): Text
    var
        Row: Record "XTF Row";
        Line: Record "XTF Line";
    begin
        PortName := NewPort;
        Who := NewWho;
        What := NewWhat;
        Given := NewGiven;
        Second := NewSecond;
        Log := '';
        Data := '';
        RowId := 0;
        Lines := 0;
        Exports := 0;
        Done := false;
        Third := false;
        Row.DeleteAll();
        Line.DeleteAll();
        AddRow(10);
        AddRow(20);
        AddRow(30);
        AddLine(110, 'a', 3, 10);
        AddLine(120, 'b', 1, 10);
        AddLine(130, 'c', 2, 10);
        AddLine(210, 'd', 2, 20);
        AddLine(220, 'e', 1, 20);
        AddLine(310, 'f', 2, 30);
        AddLine(320, 'g', 1, 30);
        Commit();
        if not Codeunit.Run(Codeunit::"XTN Run") then
            Data := 'ERR ' + CopyStr(GetLastErrorText(), 1, 200);
        exit(Data + '~' + Log);
    end;

    local procedure AddRow(Id: Integer)
    var
        Row: Record "XTF Row";
    begin
        Row.Id := Id;
        Row.Insert();
    end;

    local procedure AddLine(Id: Integer; Name: Text[10]; Other: Integer; Parent: Integer)
    var
        Line: Record "XTF Line";
    begin
        Line.Id := Id;
        Line.Name := Name;
        Line.Other := Other;
        Line.Parent := Parent;
        Line.Insert();
    end;

    procedure Name(): Text
    begin
        exit(PortName);
    end;

    procedure WithView(): Boolean
    begin
        exit((Given <> '') and (Who <> 'VB'));
    end;

    procedure Again(): Boolean
    begin
        exit(Who in ['Z', 'VV', 'VB', 'VE']);
    end;

    procedure Thrice(): Boolean
    begin
        exit(Third);
    end;

    procedure Between(): Boolean
    begin
        exit(Who in ['VB', 'VE']);
    end;

    local procedure Reads(Tag: Text; var L: Record "XTF Line")
    var
        Other: Record "XTF Line";
        Copied: Record "XTF Line";
        Named: Record "XTF Row";
        Group: Integer;
        Own: Integer;
    begin
        Own := L.FilterGroup();
        Copied.Copy(L);
        Other.CopyFilters(L);
        L.CopyFilter(Parent, Named.Id);
        Log += StrSubstNo('{%1 f=%2 has=%3 v=%4 w=%5 p=%6 ', Tag, L.GetFilters(), Format(L.HasFilter(), 0, 9), L.GetView(), L.GetView(false), L.GetFilter(Parent));
        if TryMin(L) then
            Log += 'min ';
        Log += StrSubstNo('copy=%1/%2/%3 filters=%4/%5/%6 named=%7 ', Copied.GetFilters(), Format(Copied.HasFilter(), 0, 9), Copied.Count(), Other.GetFilters(), Format(Other.HasFilter(), 0, 9), Other.Count(), Named.GetFilters());
        Log += ByValue(L);
        for Group := 1 to 7 do begin
            L.FilterGroup(Group);
            Log += StrSubstNo('%1:%2/%3 ', Group, L.GetFilters(), Format(L.HasFilter(), 0, 9));
        end;
        L.FilterGroup(-1);
        Log += StrSubstNo('-1:%1/%2} ', L.GetFilters(), Format(L.HasFilter(), 0, 9));
        L.FilterGroup(Own);
    end;

    local procedure ByValue(L: Record "XTF Line"): Text
    begin
        exit(StrSubstNo('val=%1/%2/%3 ', L.GetFilters(), Format(L.HasFilter(), 0, 9), L.Count()));
    end;

    [TryFunction]
    local procedure TryMin(var L: Record "XTF Line")
    begin
        L.GetRangeMin(Parent);
    end;

    procedure SetData(D: Text)
    begin
        Data := D;
    end;

    procedure ViewOf(var L: Record "XTF Line")
    begin
        Act(L, Given);
    end;

    procedure At(Here: Text; var L: Record "XTF Line")
    begin
        if Here = 'I' then
            Exports += 1;
        if Here = Who then
            Act(L, What);
    end;

    procedure GetRow(var H: Record "XTF Row"; var L: Record "XTF Line")
    begin
        RowId := H.Id;
        Log += 'h' + Format(RowId) + ' ';
        if (Who in ['A1', 'VA1']) and (RowId = 10) or (Who = 'A2') and (RowId = 20) then
            Act(L, What);
    end;

    procedure PreLine(var L: Record "XTF Line")
    begin
        Log += StrSubstNo('[%1 %2 %3 g%4 m%5 n%6] ', L.CurrentKey(), Format(L.Ascending(), 0, 9), L.GetFilters(), L.FilterGroup(), Format(L.MarkedOnly(), 0, 9), L.Count());
        if CopyStr(Who, 1, 1) = 'R' then begin
            if (Who = 'R') and (RowId = 10) then
                Act(L, What);
            Reads('pre', L);
        end;
        if (Who in ['P1', 'VP']) and (RowId = 10) or (Who = 'P2') and (RowId = 20) then
            Act(L, What);
    end;

    procedure GetLine(var L: Record "XTF Line"): Boolean
    begin
        Lines += 1;
        Log += Format(L.Id) + ' ';
        if (CopyStr(Who, 1, 1) = 'R') and (Lines in [1, 4]) then
            Reads('get', L);
        if (Who in ['G1', 'VG']) and (Lines = 1) then
            Act(L, What);
        if (Who = 'Z') and (Exports = 1) and (RowId = 30) and not Done then begin
            Done := true;
            Act(L, What);
        end;
        if (Second <> '') and (Exports = 2) and (Lines > 0) and (RowId = 30) then begin
            Act(L, Second);
            Second := '';
            Third := true;
        end;
        exit(Lines > 30);
    end;

    local procedure Act(var L: Record "XTF Line"; Change: Text)
    begin
        case Change of
            'KEY':
                begin
                    L.SetCurrentKey(Other);
                end;
            'DESC':
                begin
                    L.SetAscending(Id, false);
                end;
            'ASC':
                begin
                    L.Ascending(not L.Ascending());
                end;
            'FID':
                begin
                    L.SetFilter(Id, '<>310&<>220');
                end;
            'FNAME':
                begin
                    L.SetFilter(Name, '<>c&<>g');
                end;
            'FG2':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                end;
            'GROUP':
                begin
                    L.FilterGroup(2);
                end;
            'LINK':
                begin
                    L.SetRange(Parent, 10);
                end;
            'LINKG2':
                begin
                    L.FilterGroup(2);
                    L.SetRange(Parent, 10);
                    L.FilterGroup(0);
                end;
            'MARK':
                begin
                    if not L.Find() then
                        L.Get(310);
                    L.Mark(true);
                    L.MarkedOnly(true);
                end;
            'MONLY':
                begin
                    L.MarkedOnly(true);
                end;
            'RESET':
                begin
                    L.Reset();
                end;
            'VIEW':
                begin
                    L.SetView('sorting(Other) where(Id=filter(<>310&<>220))');
                end;
            'FG3':
                begin
                    L.FilterGroup(3);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                end;
            'GROUP3':
                begin
                    L.FilterGroup(3);
                end;
            'FG2GROUP3':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(3);
                end;
            'FG0GROUP2':
                begin
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(2);
                end;
            'FG2LEFT':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                end;
            'FG3LEFT':
                begin
                    L.FilterGroup(3);
                    L.SetFilter(Id, '<>310&<>220');
                end;
            'NAMEFG2LEFT':
                begin
                    L.SetFilter(Name, '<>c&<>g');
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                end;
            'FG2OTHER':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>110');
                end;
            'FG2NAME':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Name, '<>c&<>g');
                end;
            'FG0ID':
                begin
                    L.FilterGroup(0);
                    L.SetFilter(Id, '<>110');
                end;
            'FG0NAME':
                begin
                    L.FilterGroup(0);
                    L.SetFilter(Name, '<>c&<>g');
                end;
            'FG3OTHER':
                begin
                    L.FilterGroup(3);
                    L.SetFilter(Id, '<>110');
                end;
            'FG2NAME0':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                    L.SetFilter(Name, '<>c&<>g');
                end;
            'FG2KEY':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                    L.SetCurrentKey(Other);
                end;
            'FG2DESC':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                    L.Ascending(false);
                end;
            'FG2MONLY':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                    if not L.Find() then
                        L.Get(310);
                    L.Mark(true);
                    L.MarkedOnly(true);
                end;
            'FG3FG2ID0':
                begin
                    L.FilterGroup(3);
                    L.SetFilter(Id, '<>110');
                    L.FilterGroup(0);
                    L.SetFilter(Id, '<>310&<>220');
                end;
            'NAMEBACK':
                begin
                    L.SetFilter(Name, '<>c&<>g');
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>310&<>220');
                    L.FilterGroup(0);
                    L.SetRange(Name);
                end;
            'MONLYGROUP':
                begin
                    if not L.Find() then
                        L.Get(310);
                    L.Mark(true);
                    L.MarkedOnly(true);
                    L.FilterGroup(2);
                end;
            'KEYGROUP':
                begin
                    L.SetCurrentKey(Other);
                    L.FilterGroup(2);
                end;
            'FG2OTHER0':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Id, '<>110');
                    L.FilterGroup(0);
                end;
            'P30':
                begin
                    L.SetRange(Parent, 30);
                end;
            'P30TEXTFG2':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Name, '<>g');
                    L.FilterGroup(0);
                    L.SetFilter(Parent, '30');
                end;
            'P30ENDSFG2':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Name, '<>g');
                    L.FilterGroup(0);
                    L.SetFilter(Parent, '30..30');
                end;
            'IDNAME':
                begin
                    L.SetFilter(Id, '<>110');
                    L.SetFilter(Name, '<>b');
                end;
            'NAMEIDFG2':
                begin
                    L.Reset();
                    L.FilterGroup(2);
                    L.SetFilter(Name, '<>g');
                    L.FilterGroup(0);
                    L.SetFilter(Name, '<>b');
                    L.SetFilter(Id, '<>110');
                end;
            'GROUP4':
                begin
                    L.FilterGroup(4);
                end;
            'GROUP4FG2':
                begin
                    L.FilterGroup(2);
                    L.SetFilter(Name, '<>g');
                    L.FilterGroup(4);
                end;
            'KEYFID120':
                begin
                    L.SetCurrentKey(Other);
                    L.SetFilter(Id, '<>120');
                end;
        end;
    end;
}

codeunit 61946 "XTN Run"
{
    trigger OnRun()
    var
        S: Codeunit "XTN State";
        L: Record "XTF Line";
        TempBlob: Codeunit "Temp Blob";
        TempBlob2: Codeunit "Temp Blob";
        VP: XmlPort "XTN Variable";
        VW: XmlPort "XTN Variable View";
        XP: XmlPort "XTN Xml";
        XW: XmlPort "XTN Xml View";
        OutS: OutStream;
        OutS2: OutStream;
        OutS3: OutStream;
        TempBlob3: Codeunit "Temp Blob";
    begin
        S.ViewOf(L);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        TempBlob2.CreateOutStream(OutS2, TextEncoding::UTF8);
        TempBlob3.CreateOutStream(OutS3, TextEncoding::UTF8);
        case S.Name() of
            'VP':
                begin
                    if S.WithView() then
                        VP.SetTableView(L);
                    VP.SetDestination(OutS);
                    VP.Export();
                    if S.Again() then begin
                        if S.Between() then
                            VP.SetTableView(L);
                        VP.SetDestination(OutS2);
                        VP.Export();
                        if S.Thrice() then begin
                            VP.SetDestination(OutS3);
                            VP.Export();
                        end;
                    end;
                end;
            'VW':
                begin
                    if S.WithView() then
                        VW.SetTableView(L);
                    VW.SetDestination(OutS);
                    VW.Export();
                    if S.Again() then begin
                        if S.Between() then
                            VW.SetTableView(L);
                        VW.SetDestination(OutS2);
                        VW.Export();
                        if S.Thrice() then begin
                            VW.SetDestination(OutS3);
                            VW.Export();
                        end;
                    end;
                end;
            'XP':
                begin
                    if S.WithView() then
                        XP.SetTableView(L);
                    XP.SetDestination(OutS);
                    XP.Export();
                    if S.Again() then begin
                        if S.Between() then
                            XP.SetTableView(L);
                        XP.SetDestination(OutS2);
                        XP.Export();
                        if S.Thrice() then begin
                            XP.SetDestination(OutS3);
                            XP.Export();
                        end;
                    end;
                end;
            'XW':
                begin
                    if S.WithView() then
                        XW.SetTableView(L);
                    XW.SetDestination(OutS);
                    XW.Export();
                    if S.Again() then begin
                        if S.Between() then
                            XW.SetTableView(L);
                        XW.SetDestination(OutS2);
                        XW.Export();
                        if S.Thrice() then begin
                            XW.SetDestination(OutS3);
                            XW.Export();
                        end;
                    end;
                end;
        end;
        S.SetData(TextOf(TempBlob) + (S.Again() ? '//' + TextOf(TempBlob2) : '') + (S.Thrice() ? '//' + TextOf(TempBlob3) : ''));
    end;

    local procedure TextOf(var TempBlob: Codeunit "Temp Blob") Result: Text
    var
        InS: InStream;
        Part: Text;
        Cr: Char;
        Lf: Char;
    begin
        Cr := 13;
        Lf := 10;
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            Result += Part;
        end;
        // The Xml declaration is the same in every export.
        Result := DelChr(Result, '=', Format(Cr) + Format(Lf)).Replace('<?xml version="1.0" encoding="UTF-8" standalone="no"?>', '');
    end;
}
