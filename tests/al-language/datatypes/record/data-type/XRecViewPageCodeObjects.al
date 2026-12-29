// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: own objects 72641..72643
// Fixtures of XRecViewPageCodeTests.al: a table, cards, a list, page extensions, a log and event subscribers.

codeunit 72641 "XPV Log"
{
    SingleInstance = true;

    var
        Mode: Text;
        Done: Boolean;
        HasWritten: Boolean;
        Written: Text;
        Diff: Text;
        Lost: Text;

    procedure S(F: Text; K: Text; Asc: Boolean; Marked: Boolean; G: Integer; Loaded: Boolean) R: Text
    begin
        R := F;
        if K <> 'Code' then
            R += '#' + K;
        if not Asc then
            R += '#desc';
        if Marked then
            R += '#mk';
        if G <> 0 then
            R += '#g' + Format(G);
        // Loaded is read but left out: it is a load state of the fields, not part of the view
    end;

    procedure Add1(Tag: Text; State: Text)
    begin
        Add2(Tag, State, State);
    end;

    procedure Add2(Tag: Text; X: Text; R: Text)
    begin
        if (X <> R) and (Diff = '') then
            Diff := Tag + ' x=' + X + ' r=' + R;
        if Tag.EndsWith('*') then begin
            HasWritten := true;
            Written := R;
        end else
            if HasWritten and (R <> Written) and (Lost = '') then
                Lost := Tag + ' r=' + R;
    end;

    procedure Summary(): Text
    begin
        if Diff <> '' then
            exit('differ at ' + Diff);
        if Lost <> '' then
            exit('changed later at ' + Lost);
        if not HasWritten then
            exit('one view, no write');
        exit('one view ' + Written);
    end;

    procedure Reset()
    begin
        Mode := '';
        Done := false;
        HasWritten := false;
        Written := '';
        Diff := '';
        Lost := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure RowOn(): Boolean
    begin
        exit(Mode.StartsWith('row'));
    end;

    procedure Hit(Place: Text): Boolean
    begin
        if Done or (Mode = '') then
            exit(false);
        if Mode.Split(':').Get(2) <> Place then
            exit(false);
        Done := true;
        exit(true);
    end;

    procedure Act(): Text
    begin
        exit(Mode.Split(':').Get(3) + ':' + Mode.Split(':').Get(4));
    end;

    procedure Write(): Text
    begin
        if Mode = '' then
            exit('');
        exit(Mode.Split(':').Get(4));
    end;
}

table 72641 "XPV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; K; Text[50]) { }
        field(4; Amount; Integer) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
        key(K2; K) { }
    }

    trigger OnDelete()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        if not Log.RowOn() then
            exit;
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('TD', XS, RS);
        if Log.Hit('TD') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'x:excl':
                    begin
                        xRec.SetRange(Code, 'R1', 'R2');
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
                'r:excl':
                    begin
                        Rec.SetRange(Code, 'R1', 'R2');
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('TD*', XS, RS);
        end;
    end;
    trigger OnModify()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        if not Log.RowOn() then
            exit;
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('TM', XS, RS);
        if Log.Hit('TM') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'x:excl':
                    begin
                        xRec.SetRange(Code, 'R1', 'R2');
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
                'r:excl':
                    begin
                        Rec.SetRange(Code, 'R1', 'R2');
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('TM*', XS, RS);
        end;
    end;
}

codeunit 72642 "XPV Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XPV Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteEvent(var Rec: Record "XPV Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        if Rec.IsTemporary() then
            exit;
        if not Log.RowOn() then
            exit;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add1('BD', RS);
        if Log.Hit('BD') then begin
            case Log.Act() of
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
                'r:excl':
                    begin
                        Rec.SetRange(Code, 'R1', 'R2');
                    end;
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add1('BD*', RS);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XPV Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent(var Rec: Record "XPV Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        if Rec.IsTemporary() then
            exit;
        if not Log.RowOn() then
            exit;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add1('AD', RS);
        if Log.Hit('AD') then begin
            case Log.Act() of
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
                'r:excl':
                    begin
                        Rec.SetRange(Code, 'R1', 'R2');
                    end;
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add1('AD*', RS);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XPV Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModifyEvent(var Rec: Record "XPV Row"; var xRec: Record "XPV Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        if Rec.IsTemporary() then
            exit;
        if not Log.RowOn() then
            exit;
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('BM', XS, RS);
        if Log.Hit('BM') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'x:excl':
                    begin
                        xRec.SetRange(Code, 'R1', 'R2');
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
                'r:excl':
                    begin
                        Rec.SetRange(Code, 'R1', 'R2');
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('BM*', XS, RS);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XPV Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifyEvent(var Rec: Record "XPV Row"; var xRec: Record "XPV Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        if Rec.IsTemporary() then
            exit;
        if not Log.RowOn() then
            exit;
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('AM', XS, RS);
        if Log.Hit('AM') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'x:excl':
                    begin
                        xRec.SetRange(Code, 'R1', 'R2');
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
                'r:excl':
                    begin
                        Rec.SetRange(Code, 'R1', 'R2');
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('AM*', XS, RS);
        end;
    end;

}

page 72641 "XPV Card"
{
    PageType = Card;
    SourceTable = "XPV Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('VA', XS, RS);
                        if Log.Hit('VA') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('VA*', XS, RS);
                        end;
                    end;
                }
                field(LU; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('LU', XS, RS);
                        if Log.Hit('LU') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('LU*', XS, RS);
                        end;
                        exit(false);
                    end;
                }
                field(AE; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('AE', XS, RS);
                        if Log.Hit('AE') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('AE*', XS, RS);
                        end;
                    end;
                }
                field(DD; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('DD', XS, RS);
                        if Log.Hit('DD') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('DD*', XS, RS);
                        end;
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                    trigger OnAction()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('AC', XS, RS);
                        if Log.Hit('AC') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('AC*', XS, RS);
                        end;
                    end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('OO', XS, RS);
        if Log.Hit('OO') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('OO*', XS, RS);
        end;
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('GR', XS, RS);
        if Log.Hit('GR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('GR*', XS, RS);
        end;
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('CR', XS, RS);
        if Log.Hit('CR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('CR*', XS, RS);
        end;
    end;
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('NR', XS, RS);
        if Log.Hit('NR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('NR*', XS, RS);
        end;
    end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('IR', XS, RS);
        if Log.Hit('IR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('IR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('MR', XS, RS);
        if Log.Hit('MR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('MR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('CL', XS, RS);
        if Log.Hit('CL') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('CL*', XS, RS);
        end;
    end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('QC', XS, RS);
        if Log.Hit('QC') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('QC*', XS, RS);
        end;
        exit(true);
    end;
}
page 72642 "XPV List"
{
    PageType = List;
    SourceTable = "XPV Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('VA', XS, RS);
                        if Log.Hit('VA') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('VA*', XS, RS);
                        end;
                    end;
                }
                field(LU; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('LU', XS, RS);
                        if Log.Hit('LU') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('LU*', XS, RS);
                        end;
                        exit(false);
                    end;
                }
                field(AE; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('AE', XS, RS);
                        if Log.Hit('AE') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('AE*', XS, RS);
                        end;
                    end;
                }
                field(DD; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('DD', XS, RS);
                        if Log.Hit('DD') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('DD*', XS, RS);
                        end;
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                    trigger OnAction()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('AC', XS, RS);
                        if Log.Hit('AC') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('AC*', XS, RS);
                        end;
                    end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('OO', XS, RS);
        if Log.Hit('OO') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('OO*', XS, RS);
        end;
    end;
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('GR', XS, RS);
        if Log.Hit('GR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('GR*', XS, RS);
        end;
    end;
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('CR', XS, RS);
        if Log.Hit('CR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('CR*', XS, RS);
        end;
    end;
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('NR', XS, RS);
        if Log.Hit('NR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('NR*', XS, RS);
        end;
    end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('IR', XS, RS);
        if Log.Hit('IR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('IR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('MR', XS, RS);
        if Log.Hit('MR') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('MR*', XS, RS);
        end;
        exit(true);
    end;
    trigger OnClosePage()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('CL', XS, RS);
        if Log.Hit('CL') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('CL*', XS, RS);
        end;
    end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('QC', XS, RS);
        if Log.Hit('QC') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('QC*', XS, RS);
        end;
        exit(true);
    end;
}
page 72643 "XPV Bare"
{
    PageType = Card;
    SourceTable = "XPV Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code)
                {
                    ApplicationArea = All;
                }
                field(KF; Rec.K)
                {
                    ApplicationArea = All;
                }
                field(Nm; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('VA', XS, RS);
                        if Log.Hit('VA') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('VA*', XS, RS);
                        end;
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                    trigger OnAction()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('AC', XS, RS);
                        if Log.Hit('AC') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('AC*', XS, RS);
                        end;
                    end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('QC', XS, RS);
        if Log.Hit('QC') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('QC*', XS, RS);
        end;
        exit(true);
    end;
}
pageextension 72641 "XPV Card Ext" extends "XPV Card"
{
    actions
    {
        addlast(Processing)
        {
            action(XAct)
            {
                ApplicationArea = All;

                    trigger OnAction()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('XAC', XS, RS);
                        if Log.Hit('XAC') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('XAC*', XS, RS);
                        end;
                    end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('XOO', XS, RS);
        if Log.Hit('XOO') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('XOO*', XS, RS);
        end;
    end;
}
pageextension 72642 "XPV List Ext" extends "XPV List"
{
    actions
    {
        addlast(Processing)
        {
            action(XAct)
            {
                ApplicationArea = All;

                    trigger OnAction()
                    var
                        Log: Codeunit "XPV Log";
                        XS: Text;
                        RS: Text;
                    begin
                        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            xRec.FilterGroup(2);
                            XS += '+g2 ' + xRec.GetFilters();
                            xRec.FilterGroup(0);
                        end;
                        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                        if Log.Write() = 'fg2' then begin
                            Rec.FilterGroup(2);
                            RS += '+g2 ' + Rec.GetFilters();
                            Rec.FilterGroup(0);
                        end;
                        Log.Add2('XAC', XS, RS);
                        if Log.Hit('XAC') then begin
                            case Log.Act() of
                                'x:setrange':
                                    begin
                                        xRec.SetRange(K, 'K');
                                    end;
                                'x:setfilter':
                                    begin
                                        xRec.SetFilter(K, 'K*');
                                    end;
                                'x:setkey':
                                    begin
                                        xRec.SetCurrentKey(K);
                                    end;
                                'x:desc':
                                    begin
                                        xRec.Ascending(false);
                                    end;
                                'x:mark':
                                    begin
                                        xRec.Mark(true);
                                        xRec.MarkedOnly(true);
                                    end;
                                'x:fg2':
                                    begin
                                        xRec.FilterGroup(2);
                                        xRec.SetRange(K, 'K');
                                        xRec.FilterGroup(0);
                                    end;
                                'x:load':
                                    begin
                                        xRec.SetLoadFields(K);
                                    end;
                                'r:setrange':
                                    begin
                                        Rec.SetRange(K, 'K');
                                    end;
                                'r:setfilter':
                                    begin
                                        Rec.SetFilter(K, 'K*');
                                    end;
                                'r:setkey':
                                    begin
                                        Rec.SetCurrentKey(K);
                                    end;
                                'r:desc':
                                    begin
                                        Rec.Ascending(false);
                                    end;
                                'r:mark':
                                    begin
                                        Rec.Mark(true);
                                        Rec.MarkedOnly(true);
                                    end;
                                'r:fg2':
                                    begin
                                        Rec.FilterGroup(2);
                                        Rec.SetRange(K, 'K');
                                        Rec.FilterGroup(0);
                                    end;
                                'r:load':
                                    begin
                                        Rec.SetLoadFields(K);
                                    end;
                            end;
                            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                xRec.FilterGroup(2);
                                XS += '+g2 ' + xRec.GetFilters();
                                xRec.FilterGroup(0);
                            end;
                            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
                            if Log.Write() = 'fg2' then begin
                                Rec.FilterGroup(2);
                                RS += '+g2 ' + Rec.GetFilters();
                                Rec.FilterGroup(0);
                            end;
                            Log.Add2('XAC*', XS, RS);
                        end;
                    end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Log";
        XS: Text;
        RS: Text;
    begin
        XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            xRec.FilterGroup(2);
            XS += '+g2 ' + xRec.GetFilters();
            xRec.FilterGroup(0);
        end;
        RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
        if Log.Write() = 'fg2' then begin
            Rec.FilterGroup(2);
            RS += '+g2 ' + Rec.GetFilters();
            Rec.FilterGroup(0);
        end;
        Log.Add2('XOO', XS, RS);
        if Log.Hit('XOO') then begin
            case Log.Act() of
                'x:setrange':
                    begin
                        xRec.SetRange(K, 'K');
                    end;
                'x:setfilter':
                    begin
                        xRec.SetFilter(K, 'K*');
                    end;
                'x:setkey':
                    begin
                        xRec.SetCurrentKey(K);
                    end;
                'x:desc':
                    begin
                        xRec.Ascending(false);
                    end;
                'x:mark':
                    begin
                        xRec.Mark(true);
                        xRec.MarkedOnly(true);
                    end;
                'x:fg2':
                    begin
                        xRec.FilterGroup(2);
                        xRec.SetRange(K, 'K');
                        xRec.FilterGroup(0);
                    end;
                'x:load':
                    begin
                        xRec.SetLoadFields(K);
                    end;
                'r:setrange':
                    begin
                        Rec.SetRange(K, 'K');
                    end;
                'r:setfilter':
                    begin
                        Rec.SetFilter(K, 'K*');
                    end;
                'r:setkey':
                    begin
                        Rec.SetCurrentKey(K);
                    end;
                'r:desc':
                    begin
                        Rec.Ascending(false);
                    end;
                'r:mark':
                    begin
                        Rec.Mark(true);
                        Rec.MarkedOnly(true);
                    end;
                'r:fg2':
                    begin
                        Rec.FilterGroup(2);
                        Rec.SetRange(K, 'K');
                        Rec.FilterGroup(0);
                    end;
                'r:load':
                    begin
                        Rec.SetLoadFields(K);
                    end;
            end;
            XS := Log.S(xRec.GetFilters(), xRec.CurrentKey(), xRec.Ascending(), xRec.MarkedOnly(), xRec.FilterGroup(), xRec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                xRec.FilterGroup(2);
                XS += '+g2 ' + xRec.GetFilters();
                xRec.FilterGroup(0);
            end;
            RS := Log.S(Rec.GetFilters(), Rec.CurrentKey(), Rec.Ascending(), Rec.MarkedOnly(), Rec.FilterGroup(), Rec.AreFieldsLoaded(Amount));
            if Log.Write() = 'fg2' then begin
                Rec.FilterGroup(2);
                RS += '+g2 ' + Rec.GetFilters();
                Rec.FilterGroup(0);
            end;
            Log.Add2('XOO*', XS, RS);
        end;
    end;
}
