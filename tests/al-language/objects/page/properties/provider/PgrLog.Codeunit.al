// The log of the "PGR" tests. A page trigger writes "name@letter". The letter stands for one filter report:
// what the trigger read from Rec. Letters A to N are built in Known(); a report that is none of them
// is written out in full, so a failing test shows it.
// singleinstance-shared-on-purpose: the log is not under test; every test calls Reset() before it opens its page.
codeunit 94051 "PGR Log"
{
    SingleInstance = true;

    var
        Steps: Text;
        IsShort: Boolean;
        ZeroGuidTxt: Label '{00000000-0000-0000-0000-000000000000}', Locked = true;
        RowGuidTxt: Label '{11111111-2222-3333-4444-555555555555}', Locked = true;

    procedure Reset()
    begin
        Steps := '';
        IsShort := false;
    end;

    // Trig then writes "name@fg/count{filters of group 0}[Int Ref,Code Ref,Guid Ref,Kind of group 4]" instead of a letter.
    procedure ShortReports()
    begin
        IsShort := true;
    end;

    procedure Step(Name: Text)
    begin
        Steps += ' ' + Name;
    end;

    procedure Trig(Name: Text; var Det: Record "PGR Detail")
    begin
        if IsShort then
            Steps += ' ' + Name + '@' + ShortReport(Det)
        else
            Steps += ' ' + Name + '@' + Letter(Describe(Det));
    end;

    // The guid of the stored row is written as G.
    local procedure ShortReport(var Det: Record "PGR Detail") R: Text
    var
        StartGroup: Integer;
        GuidFilter: Text;
    begin
        StartGroup := Det.FilterGroup();
        R := Format(StartGroup) + '/' + Format(Det.Count());
        Det.FilterGroup(0);
        if Det.HasFilter() then
            R += '{' + Det.GetFilters() + '}';
        Det.FilterGroup(4);
        if Det.HasFilter() then begin
            GuidFilter := Det.GetFilter("Guid Ref");
            if GuidFilter = RowGuidTxt then
                GuidFilter := 'G';
            R += '[' + Det.GetFilter("Int Ref") + ',' + Det.GetFilter("Code Ref") + ',' + GuidFilter + ',' + Det.GetFilter(Kind) + ']';
        end;
        Det.FilterGroup(StartGroup);
    end;

    procedure Result(): Text
    begin
        exit(DelChr(Steps, '<', ' '));
    end;

    local procedure Letter(R: Text): Text
    var
        I: Integer;
    begin
        for I := 1 to 14 do
            if R = Known(I) then
                exit(CopyStr('ABCDEFGHIJKLMN', I, 1));
        exit('?{' + R + '}');
    end;

    local procedure Known(I: Integer): Text
    begin
        // NoLink(filter group, count, count of an unfiltered view of the table)
        // Linked(filter group, count, Int Ref, Code Ref, Guid Ref, Kind filtered, count of the copy,
        //        count without the Int Ref filter, count without the three link filters)
        case I of
            1:
                exit(NoLink(0, 2, 2));
            2:
                exit(Linked(0, 1, 10, 'K1', RowGuidTxt, false, 1, 1, 2));
            3:
                exit(NoLink(0, 1, 1));
            4:
                exit(Linked(0, 1, 10, 'K1', RowGuidTxt, false, 1, 1, 1));
            5:
                exit(NoLink(0, 0, 2));
            6:
                exit(Linked(0, 0, 10, 'K1', RowGuidTxt, false, 1, 1, 2));
            7:
                exit(Linked(4, 1, 10, 'K1', RowGuidTxt, false, 1, 1, 2));
            8:
                exit(NoLink(4, 1, 2));
            9:
                exit(Linked(4, 0, 0, '', ZeroGuidTxt, false, 1, 1, 2));
            10:
                exit(Linked(4, 1, 0, '', ZeroGuidTxt, false, 1, 1, 2));
            11:
                exit(Linked(0, 0, 0, '', ZeroGuidTxt, false, 1, 1, 2));
            12:
                exit(Linked(0, 1, 10, 'K1', RowGuidTxt, true, 1, 1, 2));
            13:
                exit(Linked(0, 0, 77, 'K7', ZeroGuidTxt, false, 0, 0, 2));
            14:
                exit(Linked(0, 1, 0, '', ZeroGuidTxt, false, 1, 1, 2));
        end;
    end;

    local procedure NoLink(Fg: Integer; N: Integer; Copies: Integer): Text
    var
        C: Text;
    begin
        C := Format(Copies);
        exit(Head(Fg, N) + ' g4{hf=false all=[] int=[] code=[] guid=[] kind=[] view=[VERSION(1) SORTING(Field1)]}' +
            ' int:' + NoFilterError('Int Ref') + '..' + NoFilterError('Int Ref') +
            ' code:' + NoFilterError('Code Ref') + '..' + NoFilterError('Code Ref') +
            ' guid:' + NoFilterError('Guid Ref') + '..' + NoFilterError('Guid Ref') +
            ' ref2=[]ERR ref3=[]ERR ref4=[]ERR copy(n=' + C + ' fg=4) -int(n=' + C + ') -all(n=' + C + ')' +
            ' copyfilters(n=' + C + ' all=[]) copyfilter([] n=' + C + ') refilter([] n=' + C + ') setview([] n=' + C + ')');
    end;

    local procedure NoFilterError(FieldName: Text): Text
    begin
        exit('(Specify a filter for the ' + FieldName + ' field in the PGR Detail table.)');
    end;

    local procedure Head(Fg: Integer; N: Integer): Text
    begin
        exit('fg=' + Format(Fg) + ' n=' + Format(N) + ' e=' + Format(N = 0, 0, 9));
    end;

    local procedure Linked(Fg: Integer; N: Integer; IntRef: Integer; CodeRef: Text; GuidRef: Text; KindFiltered: Boolean; Copies: Integer; NoInt: Integer; NoLinkCount: Integer): Text
    var
        I: Text;
        C: Text;
        CodeFilter: Text;
        KindAll: Text;
        KindValue: Text;
        KindView: Text;
        All: Text;
        Ref3: Text;
    begin
        I := Format(IntRef);
        C := Format(Copies);
        CodeFilter := CodeRef;
        Ref3 := CodeRef;
        if CodeRef = '' then
            CodeFilter := '''''';
        if KindFiltered then begin
            KindAll := ', Kind: 0';
            KindValue := '0';
            KindView := ',Field5=1(0)';
        end;
        All := 'Int Ref: ' + I + ', Code Ref: ' + CodeFilter + ', Guid Ref: ' + GuidRef + KindAll;
        exit(Head(Fg, N) + ' g4{hf=true all=[' + All + '] int=[' + I + '] code=[' + CodeFilter + '] guid=[' + GuidRef + '] kind=[' + KindValue +
            '] view=[VERSION(1) SORTING(Field1) WHERE(Field2=1(' + I + '),Field3=1(' + CodeFilter + '),Field4=1(' + GuidRef + ')' + KindView + ')]}' +
            ' int:' + I + '..' + I + ' code:<' + CodeRef + '>..<' + CodeRef + '> guid:' + GuidRef + '..' + GuidRef +
            ' ref2=[' + I + ']' + I + ' ref3=[' + CodeFilter + ']' + Ref3 + ' ref4=[' + GuidRef + ']' + GuidRef +
            ' copy(n=' + C + ' fg=4) -int(n=' + Format(NoInt) + ') -all(n=' + Format(NoLinkCount) + ')' +
            ' copyfilters(n=' + C + ' all=[' + All + ']) copyfilter([' + I + '] n=' + C + ') refilter([' + I + '] n=' + C + ') setview([' + I + '] n=' + C + ')');
    end;

    local procedure Describe(var Det: Record "PGR Detail") R: Text
    var
        Copied: Record "PGR Detail";
        Other: Record "PGR Detail";
        Ref: RecordRef;
        Fld: FieldRef;
        StartGroup: Integer;
        G: Integer;
        I: Integer;
        V: Variant;
    begin
        StartGroup := Det.FilterGroup();
        R := 'fg=' + Format(StartGroup) + ' n=' + Format(Det.Count()) + ' e=' + Format(Det.IsEmpty(), 0, 9);
        for G := 0 to 6 do begin
            Det.FilterGroup(G);
            if Det.HasFilter() or (G = 4) then
                R += ' g' + Format(G) + '{hf=' + Format(Det.HasFilter(), 0, 9) + ' all=[' + Det.GetFilters() + '] int=[' + Det.GetFilter("Int Ref")
                    + '] code=[' + Det.GetFilter("Code Ref") + '] guid=[' + Det.GetFilter("Guid Ref") + '] kind=[' + Det.GetFilter(Kind) + '] view=[' + Det.GetView(false) + ']}';
        end;
        Det.FilterGroup(4);
        R += ' int:' + MinInt(Det) + '..' + MaxInt(Det);
        R += ' code:' + MinCode(Det) + '..' + MaxCode(Det);
        R += ' guid:' + MinGuid(Det) + '..' + MaxGuid(Det);
        // the same filters read through a RecordRef
        Ref.GetTable(Det);
        Ref.FilterGroup(4);
        for I := 2 to 4 do begin
            Fld := Ref.Field(I);
            R += ' ref' + Format(I) + '=[' + Fld.GetFilter() + ']';
            if TryRefMax(Fld, V) then
                R += Format(V, 0, 9)
            else
                R += 'ERR';
        end;
        // moved to another variable
        Copied.Copy(Det);
        R += ' copy(n=' + Format(Copied.Count()) + ' fg=' + Format(Copied.FilterGroup()) + ')';
        Copied.FilterGroup(4);
        Copied.SetRange("Int Ref");
        R += ' -int(n=' + Format(Copied.Count()) + ')';
        Copied.SetRange("Code Ref");
        Copied.SetRange("Guid Ref");
        R += ' -all(n=' + Format(Copied.Count()) + ')';
        Other.CopyFilters(Det);
        R += ' copyfilters(n=' + Format(Other.Count()) + ' all=[' + Other.GetFilters() + '])';
        Other.Reset();
        if TryCopyFilter(Det, Other) then
            R += ' copyfilter([' + Other.GetFilter("Int Ref") + '] n=' + Format(Other.Count()) + ')'
        else
            R += ' copyfilter(ERR ' + GetLastErrorText() + ')';
        Other.Reset();
        if TrySetFilter(Det, Other) then
            R += ' refilter([' + Other.GetFilter("Int Ref") + '] n=' + Format(Other.Count()) + ')'
        else
            R += ' refilter(ERR ' + GetLastErrorText() + ')';
        Other.Reset();
        if TrySetView(Det, Other) then
            R += ' setview([' + Other.GetFilter("Int Ref") + '] n=' + Format(Other.Count()) + ')'
        else
            R += ' setview(ERR ' + GetLastErrorText() + ')';
        Det.FilterGroup(StartGroup);
    end;

    [TryFunction]
    local procedure TryRefMax(var Fld: FieldRef; var V: Variant)
    begin
        V := Fld.GetRangeMax();
    end;

    [TryFunction]
    local procedure TryCopyFilter(var Det: Record "PGR Detail"; var Other: Record "PGR Detail")
    begin
        Det.CopyFilter("Int Ref", Other."Int Ref");
    end;

    [TryFunction]
    local procedure TrySetFilter(var Det: Record "PGR Detail"; var Other: Record "PGR Detail")
    begin
        Other.SetFilter("Int Ref", Det.GetFilter("Int Ref"));
    end;

    [TryFunction]
    local procedure TrySetView(var Det: Record "PGR Detail"; var Other: Record "PGR Detail")
    begin
        Other.SetView(Det.GetView());
    end;

    local procedure MinInt(var Det: Record "PGR Detail"): Text
    var
        V: Integer;
    begin
        if TryMinInt(Det, V) then
            exit(Format(V, 0, 9));
        exit('(' + GetLastErrorText() + ')');
    end;

    local procedure MaxInt(var Det: Record "PGR Detail"): Text
    var
        V: Integer;
    begin
        if TryMaxInt(Det, V) then
            exit(Format(V, 0, 9));
        exit('(' + GetLastErrorText() + ')');
    end;

    local procedure MinCode(var Det: Record "PGR Detail"): Text
    var
        V: Code[10];
    begin
        if TryMinCode(Det, V) then
            exit('<' + V + '>');
        exit('(' + GetLastErrorText() + ')');
    end;

    local procedure MaxCode(var Det: Record "PGR Detail"): Text
    var
        V: Code[10];
    begin
        if TryMaxCode(Det, V) then
            exit('<' + V + '>');
        exit('(' + GetLastErrorText() + ')');
    end;

    local procedure MinGuid(var Det: Record "PGR Detail"): Text
    var
        V: Guid;
    begin
        if TryMinGuid(Det, V) then
            exit(Format(V, 0, 9));
        exit('(' + GetLastErrorText() + ')');
    end;

    local procedure MaxGuid(var Det: Record "PGR Detail"): Text
    var
        V: Guid;
    begin
        if TryMaxGuid(Det, V) then
            exit(Format(V, 0, 9));
        exit('(' + GetLastErrorText() + ')');
    end;

    [TryFunction]
    local procedure TryMinInt(var Det: Record "PGR Detail"; var V: Integer)
    begin
        V := Det.GetRangeMin("Int Ref");
    end;

    [TryFunction]
    local procedure TryMaxInt(var Det: Record "PGR Detail"; var V: Integer)
    begin
        V := Det.GetRangeMax("Int Ref");
    end;

    [TryFunction]
    local procedure TryMinCode(var Det: Record "PGR Detail"; var V: Code[10])
    begin
        V := Det.GetRangeMin("Code Ref");
    end;

    [TryFunction]
    local procedure TryMaxCode(var Det: Record "PGR Detail"; var V: Code[10])
    begin
        V := Det.GetRangeMax("Code Ref");
    end;

    [TryFunction]
    local procedure TryMinGuid(var Det: Record "PGR Detail"; var V: Guid)
    begin
        V := Det.GetRangeMin("Guid Ref");
    end;

    [TryFunction]
    local procedure TryMaxGuid(var Det: Record "PGR Detail"; var V: Guid)
    begin
        V := Det.GetRangeMax("Guid Ref");
    end;
}
