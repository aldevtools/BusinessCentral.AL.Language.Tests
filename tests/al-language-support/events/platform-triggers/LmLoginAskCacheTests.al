// Reads every cache of the probe into the observer; also used by the OnPrem and Tests-TestLibraries test apps.
codeunit 75901 "LT LA Reader"
{
    procedure ObserveCaches(var Observer: Codeunit "Probe Observer"; OwnAsks: Integer)
    var
        AskCache: Codeunit "LT LA XA Ask Cache";
        SideCache: Codeunit "LT LA XA Side Cache";
        GtmCache: Codeunit "LT LA XA GTM Cache";
        Later: Codeunit "LT LA XA Later Cache";
        Bumped: Codeunit "LT LA XA Bumped Cache";
        Mixed: Codeunit "LT LA XA Mixed Cache";
        EventCache: Codeunit "LT LA XA Event Cache";
        Foreign: Codeunit "LT LA XA Foreign Cache";
        Nested: Codeunit "LT LA XA Nested Cache";
    begin
        Observer.Observe('ask last', AskCache.GetLastAsk());
        Observer.Observe('ask asked', Format(AskCache.GetAsked()));
        Observer.Observe('ask count', Format(AskCache.GetAskCount()));
        Observer.Observe('ask seen count', Format(AskCache.GetSeenCount()));
        Observer.Observe('ask seen', AskCache.GetSeen());
        Observer.Observe('ask buf', AskCache.GetBuf());
        Observer.Observe('ask buf current key', Format(AskCache.GetBufCurrentKey()));
        Observer.Observe('ask rows current key', Format(AskCache.GetRowsCurrentKey()));
        Observer.Observe('ask rows key in the ask of T1', AskCache.GetRowsKeyInAskT1());
        Observer.Observe('ask install rows current key', Format(AskCache.GetInstallRowsCurrentKey()));
        Observer.Observe('side notes', Format(SideCache.Get()));
        Observer.Observe('own asks', Format(OwnAsks));
        Observer.Observe('gtm count', Format(GtmCache.Get()));
        Observer.Observe('later', Format(Later.Get()));
        Observer.Observe('bumped', Format(Bumped.Get()));
        Observer.Observe('mixed', Format(Mixed.Get()));
        Observer.Observe('event', Format(EventCache.Get()));
        Observer.Observe('foreign', Format(Foreign.Get()));
        Observer.Observe('nested', Format(Nested.Get()));
    end;

    // The order of the notes: each ask inside the login subscriber whose write caused it.
    procedure ObserveOrder(var Observer: Codeunit "Probe Observer")
    var
        Notes: Codeunit "LT LA XA Notes";
        Text: Text;
    begin
        Text := Notes.Get();
        Observer.Observe('notes', Text);
        Observer.Observe('T1 asked once, inside L1', Format(Inside(Text, 'L1-start;', 'ask-T1;', 'L1-end;')));
        Observer.Observe('T2 asked once, inside L2', Format(Inside(Text, 'L2-start;', 'ask-T2;', 'L2-end;')));
        Observer.Observe('T3 asked once, inside the insert event of T1', Format(Inside(Text, 'ins-T1-start;', 'ask-T3;', 'ins-T1-end;')));
        Observer.Observe('insert event of T1 inside L1', Format(Inside(Text, 'L1-start;', 'ins-T1-start;', 'L1-end;')));
        Observer.Observe('L1 ends before L2 starts', Format(Before(Text, 'L1-end;', 'L2-start;')));
        Observer.Observe('L2 ends before the login subscriber of the corpus app', Format(Before(Text, 'L2-end;', 'main-login;')));
    end;

    procedure T1Id(): Integer
    begin
        exit(Database::"LT LA XA T1");
    end;

    // Called by the install codeunit of the OnPrem test app: one row of T1 that stays.
    procedure InstallWriteT1()
    var
        Row: Record "LT LA XA T1";
    begin
        Row.Init();
        Row."No." := 7;
        Row.Tag := 'install';
        if Row.Insert() then;
    end;

    local procedure Inside(Text: Text; Start: Text; Middle: Text; Stop: Text): Boolean
    begin
        if (Occurrences(Text, Start) <> 1) or (Occurrences(Text, Middle) <> 1) or (Occurrences(Text, Stop) <> 1) then
            exit(false);
        exit((StrPos(Text, Start) < StrPos(Text, Middle)) and (StrPos(Text, Middle) < StrPos(Text, Stop)));
    end;

    local procedure Before(Text: Text; First: Text; Second: Text): Boolean
    begin
        if (Occurrences(Text, First) <> 1) or (Occurrences(Text, Second) <> 1) then
            exit(false);
        exit(StrPos(Text, First) < StrPos(Text, Second));
    end;

    local procedure Occurrences(Text: Text; Part: Text): Integer
    var
        Rest: Text;
        Count: Integer;
        Pos: Integer;
    begin
        Rest := Text;
        Pos := StrPos(Rest, Part);
        while Pos > 0 do begin
            Count += 1;
            Rest := CopyStr(Rest, Pos + StrLen(Part));
            Pos := StrPos(Rest, Part);
        end;
        exit(Count);
    end;
}
