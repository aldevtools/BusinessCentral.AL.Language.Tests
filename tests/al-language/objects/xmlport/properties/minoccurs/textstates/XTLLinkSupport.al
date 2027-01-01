// State and runner of the "XTL" ports.
codeunit 61803 "XTL State"
{
    SingleInstance = true;

    var
        PortName: Text;
        Who: Text;
        What: Text;
        Given: Text;
        Mode: Text;
        Log: Text;
        Data: Text;
        RowId: Integer;
        Pass: Integer;
        Lines: Integer;
        Exports: Integer;
        Acted: Boolean;

    procedure RunCell(NewPort: Text; NewWho: Text; NewWhat: Text; NewGiven: Text; NewMode: Text): Text
    var
        Row: Record "XTL Head";
        Line: Record "XTL Line";
        Mid: Record "XTL Mid";
    begin
        PortName := NewPort;
        Who := NewWho;
        What := NewWhat;
        Given := NewGiven;
        Mode := NewMode;
        Log := '';
        Data := '';
        RowId := 0;
        Pass := 0;
        Lines := 0;
        Exports := 0;
        Acted := false;
        Row.DeleteAll();
        Line.DeleteAll();
        Mid.DeleteAll();
        AddRow(10);
        AddRow(20);
        AddRow(30);
        AddMid(1010, 10);
        AddMid(1020, 10);
        AddMid(2010, 20);
        AddMid(3010, 30);
        AddLine(110, 'a', 3, 10);
        AddLine(210, 'd', 2, 20);
        AddLine(310, 'f', 2, 30);
        if not Mode.Contains('1') then begin
            AddLine(120, 'b', 1, 10);
            AddLine(130, 'c', 2, 10);
            AddLine(220, 'e', 1, 20);
            AddLine(320, 'g', 1, 30);
        end;
        Commit();
        if not Codeunit.Run(Codeunit::"XTL Run") then
            Data := 'ERR ' + CopyStr(GetLastErrorText(), 1, 200);
        exit(Data + '~' + Log);
    end;

    local procedure AddRow(Id: Integer)
    var
        Row: Record "XTL Head";
    begin
        Row.Id := Id;
        Row.Ref := Id;
        Row.Insert();
    end;

    local procedure AddMid(Id: Integer; Parent: Integer)
    var
        Mid: Record "XTL Mid";
    begin
        Mid.Id := Id;
        Mid.Parent := Parent;
        Mid.Insert();
    end;

    local procedure AddLine(Id: Integer; Name: Text[10]; Other: Integer; Parent: Integer)
    var
        Line: Record "XTL Line";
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
        exit(Given <> '');
    end;

    procedure Again(): Boolean
    begin
        exit(Mode.Contains('2'));
    end;

    procedure SetData(D: Text)
    begin
        Data := D;
    end;

    procedure ViewOf(var L: Record "XTL Line")
    var
        H: Record "XTL Head";
    begin
        Act(H, L, Given);
    end;

    procedure PrePort(var H: Record "XTL Head"; var L: Record "XTL Line")
    begin
        Exports += 1;
        Pass := 0;
        if Who = 'I' then
            Act(H, L, What);
    end;

    procedure GetRow(var H: Record "XTL Head")
    begin
        RowId := H.Id;
        Log += 'h' + Format(RowId) + ' ';
    end;

    procedure PreLine(var H: Record "XTL Head"; var L: Record "XTL Line")
    begin
        Pass += 1;
        Texts(L);
        Log += StrSubstNo('n%1 ', L.Count());
        if (Who = 'P1') and (Pass = 1) or (Who = 'P2') and (Pass = 2) or (Who = 'PA') then begin
            Act(H, L, What);
            Log += StrSubstNo('p%1 ', L.Count());
        end;
    end;

    procedure GetLine(var H: Record "XTL Head"; var L: Record "XTL Line"): Boolean
    begin
        Lines += 1;
        Log += Format(L.Id) + ' ';
        if (Who = 'G1') and (Lines = 1) or (Who = 'GA') or (Who = 'Z') and (Exports = 1) and (RowId = 30) and not Acted then begin
            Acted := true;
            Act(H, L, What);
            Log += StrSubstNo('g%1 ', L.Count());
        end;
        exit(Lines > 30);
    end;

    procedure Held(var L: Record "XTL Line")
    begin
        Log += StrSubstNo('| held %1 n%2 ', L.Id, L.Count());
        Texts(L);
    end;

    local procedure Texts(var L: Record "XTL Line")
    var
        Group: Integer;
        Own: Integer;
    begin
        if not Mode.Contains('T') then
            exit;
        Own := L.FilterGroup();
        Log += StrSubstNo('{%1 %2 g%3 m%4 f=%5 has=%6 v=%7 ', L.CurrentKey(), Format(L.Ascending(), 0, 9), Own, Format(L.MarkedOnly(), 0, 9), L.GetFilters(), Format(L.HasFilter(), 0, 9), L.GetView());
        for Group := 1 to 7 do begin
            L.FilterGroup(Group);
            if L.GetFilters() <> '' then
                Log += StrSubstNo('%1:%2 ', Group, L.GetFilters());
        end;
        L.FilterGroup(Own);
        Log += '} ';
    end;

    local procedure Act(var H: Record "XTL Head"; var L: Record "XTL Line"; Change: Text)
    begin
        case Change of
            'KEY':
                begin
                    L.SetCurrentKey(Other);
                end;
            'FID':
                begin
                    L.SetFilter(Id, '<>310&<>220');
                end;
            'FID99':
                begin
                    L.SetFilter(Id, '<>999');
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
            'P10':
                begin
                    L.SetRange(Parent, 10);
                end;
            'P1020':
                begin
                    L.SetFilter(Parent, '10|20');
                end;
            'CLR':
                begin
                    L.SetRange(Parent);
                end;
            'G4P10':
                begin
                    L.FilterGroup(4);
                    L.SetRange(Parent, 10);
                    L.FilterGroup(0);
                end;
            'G4P1020':
                begin
                    L.FilterGroup(4);
                    L.SetFilter(Parent, '10|20');
                    L.FilterGroup(0);
                end;
            'G4ID':
                begin
                    L.FilterGroup(4);
                    L.SetFilter(Id, '<>110&<>220');
                    L.FilterGroup(0);
                end;
            'G4CLR':
                begin
                    L.FilterGroup(4);
                    L.SetRange(Parent);
                    L.FilterGroup(0);
                end;
            'RESET':
                begin
                    L.Reset();
                end;
            'MARK':
                begin
                    L.Get(310);
                    L.Mark(true);
                    L.MarkedOnly(true);
                end;
            'HREF':
                begin
                    H.Ref := 20;
                end;
            'HREF30':
                begin
                    H.Ref := 30;
                end;
            'HREF0':
                begin
                    H.Ref := 0;
                end;
            'HID':
                begin
                    H.Id := 20;
                end;
        end;
    end;
}

codeunit 61804 "XTL Run"
{
    trigger OnRun()
    var
        S: Codeunit "XTL State";
        L: Record "XTL Line";
        TempBlob: Codeunit "Temp Blob";
        TempBlob2: Codeunit "Temp Blob";
        VN: XmlPort "XTL VN";
        XN: XmlPort "XTL XN";
        VI: XmlPort "XTL VI";
        XI: XmlPort "XTL XI";
        VO: XmlPort "XTL VO";
        XO: XmlPort "XTL XO";
        VD: XmlPort "XTL VD";
        XD: XmlPort "XTL XD";
        VT: XmlPort "XTL VT";
        XT: XmlPort "XTL XT";
        VU: XmlPort "XTL VU";
        XU: XmlPort "XTL XU";
        OutS: OutStream;
        OutS2: OutStream;
    begin
        S.ViewOf(L);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        TempBlob2.CreateOutStream(OutS2, TextEncoding::UTF8);
        case S.Name() of
            'VN':
                begin
                    if S.WithView() then
                        VN.SetTableView(L);
                    VN.SetDestination(OutS);
                    VN.Export();
                    VN.Held();
                    if S.Again() then begin
                        VN.SetDestination(OutS2);
                        VN.Export();
                        VN.Held();
                    end;
                end;
            'XN':
                begin
                    if S.WithView() then
                        XN.SetTableView(L);
                    XN.SetDestination(OutS);
                    XN.Export();
                    XN.Held();
                    if S.Again() then begin
                        XN.SetDestination(OutS2);
                        XN.Export();
                        XN.Held();
                    end;
                end;
            'VI':
                begin
                    if S.WithView() then
                        VI.SetTableView(L);
                    VI.SetDestination(OutS);
                    VI.Export();
                    VI.Held();
                    if S.Again() then begin
                        VI.SetDestination(OutS2);
                        VI.Export();
                        VI.Held();
                    end;
                end;
            'XI':
                begin
                    if S.WithView() then
                        XI.SetTableView(L);
                    XI.SetDestination(OutS);
                    XI.Export();
                    XI.Held();
                    if S.Again() then begin
                        XI.SetDestination(OutS2);
                        XI.Export();
                        XI.Held();
                    end;
                end;
            'VO':
                begin
                    if S.WithView() then
                        VO.SetTableView(L);
                    VO.SetDestination(OutS);
                    VO.Export();
                    VO.Held();
                    if S.Again() then begin
                        VO.SetDestination(OutS2);
                        VO.Export();
                        VO.Held();
                    end;
                end;
            'XO':
                begin
                    if S.WithView() then
                        XO.SetTableView(L);
                    XO.SetDestination(OutS);
                    XO.Export();
                    XO.Held();
                    if S.Again() then begin
                        XO.SetDestination(OutS2);
                        XO.Export();
                        XO.Held();
                    end;
                end;
            'VD':
                begin
                    if S.WithView() then
                        VD.SetTableView(L);
                    VD.SetDestination(OutS);
                    VD.Export();
                    VD.Held();
                    if S.Again() then begin
                        VD.SetDestination(OutS2);
                        VD.Export();
                        VD.Held();
                    end;
                end;
            'XD':
                begin
                    if S.WithView() then
                        XD.SetTableView(L);
                    XD.SetDestination(OutS);
                    XD.Export();
                    XD.Held();
                    if S.Again() then begin
                        XD.SetDestination(OutS2);
                        XD.Export();
                        XD.Held();
                    end;
                end;
            'VT':
                begin
                    if S.WithView() then
                        VT.SetTableView(L);
                    VT.SetDestination(OutS);
                    VT.Export();
                    VT.Held();
                    if S.Again() then begin
                        VT.SetDestination(OutS2);
                        VT.Export();
                        VT.Held();
                    end;
                end;
            'XT':
                begin
                    if S.WithView() then
                        XT.SetTableView(L);
                    XT.SetDestination(OutS);
                    XT.Export();
                    XT.Held();
                    if S.Again() then begin
                        XT.SetDestination(OutS2);
                        XT.Export();
                        XT.Held();
                    end;
                end;
            'VU':
                begin
                    if S.WithView() then
                        VU.SetTableView(L);
                    VU.SetDestination(OutS);
                    VU.Export();
                    VU.Held();
                    if S.Again() then begin
                        VU.SetDestination(OutS2);
                        VU.Export();
                        VU.Held();
                    end;
                end;
            'XU':
                begin
                    if S.WithView() then
                        XU.SetTableView(L);
                    XU.SetDestination(OutS);
                    XU.Export();
                    XU.Held();
                    if S.Again() then begin
                        XU.SetDestination(OutS2);
                        XU.Export();
                        XU.Held();
                    end;
                end;
        end;
        S.SetData(TextOf(TempBlob) + (S.Again() ? '//' + TextOf(TempBlob2) : ''));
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
