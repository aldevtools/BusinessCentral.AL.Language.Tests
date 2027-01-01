// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: own objects 72630..72639

// Fixtures of XRecViewTests.al: two tables with a table extension and a card each, a log, a codeunit that acts and reads,
//   and event subscribers.

table 72630 "XOV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
        field(3; Other; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
        key(VKey; V) { }
    }
}

tableextension 72631 "XOV Row Ext" extends "XOV Row"
{
    fields
    {
        field(72631; Chain; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "XOV Log";
                XCopy: Record "XOV Row";
                RCopy: Record "XOV Row";
            begin
                case Log.ActAt('validate') of
                    'xRec filter':
                        xRec.SetRange(V, 'Q');
                    'xRec key':
                        xRec.SetCurrentKey(V);
                    'xRec group 2':
                        begin
                            xRec.FilterGroup(2);
                            xRec.SetRange(V, 'Q');
                        end;
                    'xRec Reset':
                        xRec.Reset();
                    'xRec mark':
                        xRec.Mark(true);
                    'xRec descending':
                        xRec.Ascending(false);
                    'Rec filter':
                        Rec.SetRange(V, 'R');
                    'Rec key':
                        Rec.SetCurrentKey(V);
                    'Rec group 2':
                        begin
                            Rec.FilterGroup(2);
                            Rec.SetRange(V, 'R');
                        end;
                    'Rec Reset':
                        Rec.Reset();
                    'Rec marked only':
                        begin
                            Rec.Mark(true);
                            Rec.MarkedOnly(true);
                        end;
                end;
                XCopy.Copy(xRec);
                RCopy.Copy(Rec);
                Log.Snap('V', xRec.K + '/' + xRec.V + ' mark=' + Format(xRec.Mark()), xRec.GetFilters() + '|' + Log.OfCopy(XCopy) + '|' + xRec.CurrentKey() + '|' + Format(xRec.Ascending()) + '|' + Format(xRec.FilterGroup()) + '|' + Format(xRec.MarkedOnly()),
                    Rec.K + '/' + Rec.V + ' mark=' + Format(Rec.Mark()), Rec.GetFilters() + '|' + Log.OfCopy(RCopy) + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending()) + '|' + Format(Rec.FilterGroup()) + '|' + Format(Rec.MarkedOnly()));
            end;
        }
        field(72632; ChainP; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "XOV Log";
            begin
                Log.Line('P r=' + K + '/' + V);
            end;
        }
        field(72633; ChainW; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "XOV Log";
            begin
                if ChainW = 1 then
                    xRec.V := 'W';
                Log.Line('W x=' + xRec.K + '/' + xRec.V + ' r=' + K + '/' + V);
            end;
        }
    }

    trigger OnAfterInsert()
    var
        Log: Codeunit "XOV Log";
        Reader: Codeunit "XOV Reader";
        XCopy: Record "XOV Row";
        RCopy: Record "XOV Row";
    begin
        case Log.ActAt('insert') of
            'view':
                begin
                    case Log.ActAt('trigger') of
                        'Rec filter':
                            Rec.SetRange(V, 'ZZ');
                        'Rec filter expression':
                            Rec.SetFilter(V, 'A*|Z*');
                        'Rec group 2':
                            begin
                                Rec.FilterGroup(2);
                                Rec.SetRange(V, 'ZZ');
                            end;
                        'Rec group 2 and back':
                            begin
                                Rec.FilterGroup(2);
                                Rec.SetRange(V, 'ZZ');
                                Rec.FilterGroup(0);
                            end;
                        'Rec key':
                            Rec.SetCurrentKey(V);
                        'Rec descending':
                            Rec.Ascending(false);
                        'Rec filter then Reset':
                            begin
                                Rec.SetRange(V, 'ZZ');
                                Rec.Reset();
                            end;
                        'Rec SetRecFilter':
                            Rec.SetRecFilter();
                        'Rec mark':
                            Rec.Mark(true);
                        'Rec marked only':
                            begin
                                Rec.Mark(true);
                                Rec.MarkedOnly(true);
                            end;
                        'xRec filter':
                            xRec.SetRange(V, 'Q');
                        'xRec key':
                            xRec.SetCurrentKey(V);
                        'xRec filter then Rec.Reset':
                            begin
                                xRec.SetRange(V, 'Q');
                                Rec.Reset();
                            end;
                    end;
                    XCopy.Copy(xRec);
                    RCopy.Copy(Rec);
                    Log.Snap('AI', xRec.K + '/' + xRec.V + ' mark=' + Format(xRec.Mark()), xRec.GetFilters() + '|' + Log.OfCopy(XCopy) + '|' + xRec.CurrentKey() + '|' + Format(xRec.Ascending()) + '|' + Format(xRec.FilterGroup()) + '|' + Format(xRec.MarkedOnly()),
                        Rec.K + '/' + Rec.V + ' mark=' + Format(Rec.Mark()), Rec.GetFilters() + '|' + Log.OfCopy(RCopy) + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending()) + '|' + Format(Rec.FilterGroup()) + '|' + Format(Rec.MarkedOnly()));
                    Validate(Chain, 1);
                    XCopy.Copy(xRec);
                    RCopy.Copy(Rec);
                    Log.Snap('AI-end', xRec.K + '/' + xRec.V + ' mark=' + Format(xRec.Mark()), xRec.GetFilters() + '|' + Log.OfCopy(XCopy) + '|' + xRec.CurrentKey() + '|' + Format(xRec.Ascending()) + '|' + Format(xRec.FilterGroup()) + '|' + Format(xRec.MarkedOnly()),
                        Rec.K + '/' + Rec.V + ' mark=' + Format(Rec.Mark()), Rec.GetFilters() + '|' + Log.OfCopy(RCopy) + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending()) + '|' + Format(Rec.FilterGroup()) + '|' + Format(Rec.MarkedOnly()));
                end;
            'reader':
                begin
                    Log.Line('AI x=' + xRec.K + '/' + xRec.V);
                    Validate(ChainP, 1);
                end;
            'write':
                begin
                    Validate(ChainW, 1);
                    Validate(ChainW, 2);
                    Log.Line('AI-end x=' + xRec.K + '/' + xRec.V + ' r=' + K + '/' + V);
                    Reader.Read(Rec, 'AI codeunit');
                end;
        end;
    end;

    procedure ReadXRec(): Text
    begin
        exit('x=' + xRec.K + '/' + xRec.V + ' f=[' + xRec.GetFilters() + ']');
    end;
}

page 72632 "XOV Card"
{
    PageType = Card;
    SourceTable = "XOV Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(V; Rec.V) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.V := 'DEF';
    end;
}

codeunit 72633 "XOV Log"
{
    SingleInstance = true;

    var
        Acts: Dictionary of [Text, Text];
        Tags: List of [Text];
        Bodies: List of [Text];

    procedure Reset()
    begin
        Clear(Acts);
        Clear(Tags);
        Clear(Bodies);
    end;

    procedure Arm(Point: Text; Act: Text)
    begin
        Acts.Set(Point, Act);
    end;

    procedure ActAt(Point: Text): Text
    var
        Act: Text;
    begin
        if Acts.Get(Point, Act) then
            exit(Act);
    end;

    // the count and the group 2 filters of a Copy of the record
    procedure OfCopy(var CopyOfRow: Record "XOV Row"): Text
    var
        Rows: Integer;
    begin
        Rows := CopyOfRow.Count();
        CopyOfRow.FilterGroup(2);
        exit(CopyOfRow.GetFilters() + '|' + Format(Rows));
    end;

    // view = filters | group 2 filters | row count | key | ascending | filter group | MarkedOnly
    procedure Snap(Tag: Text; XFields: Text; XView: Text; RFields: Text; RView: Text)
    begin
        if XView = RView then
            Add(Tag, 'x=' + XFields + ' r=' + RFields + ' both[' + RView + ']')
        else
            Add(Tag, 'x=' + XFields + ' [' + XView + '] r=' + RFields + ' [' + RView + ']');
    end;

    procedure Line(Body: Text)
    begin
        Add('', Body);
    end;

    local procedure Add(Tag: Text; Body: Text)
    begin
        if (ActAt('only') <> '') and (ActAt('only') <> Tag) then
            exit;
        Tags.Add(Tag);
        Bodies.Add(Body);
    end;

    // one line per run of equal snapshots: the moments, then what they all saw
    procedure Take() Result: Text
    var
        Index: Integer;
        Moments: Text;
    begin
        for Index := 1 to Bodies.Count() do begin
            Moments := DelChr(Moments + ' ' + Tags.Get(Index), '<', ' ');
            if Index < Bodies.Count() then
                if (Bodies.Get(Index) = Bodies.Get(Index + 1)) and (Tags.Get(Index) <> '') then
                    continue;
            if Moments <> '' then
                Result += Moments + ': ';
            Result += Bodies.Get(Index) + ' ; ';
            Moments := '';
        end;
        Reset();
    end;
}

codeunit 72634 "XOV Reader"
{
    procedure Read(var Row: Record "XOV Row"; Tag: Text)
    var
        Log: Codeunit "XOV Log";
    begin
        Log.Line(Tag + ' ' + Row.ReadXRec());
    end;
}

codeunit 72635 "XOV Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"XOV Row", 'OnBeforeValidateEvent', 'Chain', false, false)]
    local procedure SBChain(var Rec: Record "XOV Row"; var xRec: Record "XOV Row")
    var
        Log: Codeunit "XOV Log";
        XCopy: Record "XOV Row";
        RCopy: Record "XOV Row";
    begin
        case Log.ActAt('before') of
            'xRec filter':
                xRec.SetRange(V, 'Q');
            'Rec filter':
                Rec.SetRange(V, 'R');
        end;
        XCopy.Copy(xRec);
        RCopy.Copy(Rec);
        Log.Snap('SB', xRec.K + '/' + xRec.V + ' mark=' + Format(xRec.Mark()), xRec.GetFilters() + '|' + Log.OfCopy(XCopy) + '|' + xRec.CurrentKey() + '|' + Format(xRec.Ascending()) + '|' + Format(xRec.FilterGroup()) + '|' + Format(xRec.MarkedOnly()),
            Rec.K + '/' + Rec.V + ' mark=' + Format(Rec.Mark()), Rec.GetFilters() + '|' + Log.OfCopy(RCopy) + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending()) + '|' + Format(Rec.FilterGroup()) + '|' + Format(Rec.MarkedOnly()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Row", 'OnBeforeValidateEvent', 'ChainP', false, false)]
    local procedure SBChainP(var Rec: Record "XOV Row")
    var
        Log: Codeunit "XOV Log";
        Reader: Codeunit "XOV Reader";
    begin
        case Log.ActAt('reader') of
            'direct':
                Log.Line('SB ' + Rec.ReadXRec());
            'codeunit':
                Reader.Read(Rec, 'SB');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Row", 'OnAfterValidateEvent', 'Chain', false, false)]
    local procedure SAChain(var Rec: Record "XOV Row"; var xRec: Record "XOV Row")
    var
        Log: Codeunit "XOV Log";
        XCopy: Record "XOV Row";
        RCopy: Record "XOV Row";
    begin
        case Log.ActAt('after') of
            'xRec filter':
                xRec.SetRange(V, 'Q');
            'Rec filter':
                Rec.SetRange(V, 'R');
        end;
        XCopy.Copy(xRec);
        RCopy.Copy(Rec);
        Log.Snap('SA', xRec.K + '/' + xRec.V + ' mark=' + Format(xRec.Mark()), xRec.GetFilters() + '|' + Log.OfCopy(XCopy) + '|' + xRec.CurrentKey() + '|' + Format(xRec.Ascending()) + '|' + Format(xRec.FilterGroup()) + '|' + Format(xRec.MarkedOnly()),
            Rec.K + '/' + Rec.V + ' mark=' + Format(Rec.Mark()), Rec.GetFilters() + '|' + Log.OfCopy(RCopy) + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending()) + '|' + Format(Rec.FilterGroup()) + '|' + Format(Rec.MarkedOnly()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Row", 'OnAfterValidateEvent', 'ChainP', false, false)]
    local procedure SAChainP(var Rec: Record "XOV Row")
    var
        Log: Codeunit "XOV Log";
        Reader: Codeunit "XOV Reader";
    begin
        case Log.ActAt('reader') of
            'direct':
                Log.Line('SA ' + Rec.ReadXRec());
            'codeunit':
                Reader.Read(Rec, 'SA');
        end;
    end;
}

table 72636 "XOV Op"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
        field(3; Other; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
        key(VKey; V) { }
    }

    trigger OnInsert()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('TI', xRec, Rec);
    end;

    trigger OnModify()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('TM', xRec, Rec);
    end;

    trigger OnDelete()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('TD', xRec, Rec);
    end;

    trigger OnRename()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('TR', xRec, Rec);
    end;

    procedure ProcDump()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('TP', xRec, Rec);
    end;
}

tableextension 72637 "XOV Op Ext" extends "XOV Op"
{
    trigger OnBeforeInsert()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XBI', xRec, Rec);
    end;

    trigger OnInsert()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XI', xRec, Rec);
    end;

    trigger OnAfterInsert()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XAI', xRec, Rec);
    end;

    trigger OnBeforeModify()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XBM', xRec, Rec);
    end;

    trigger OnModify()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XM', xRec, Rec);
    end;

    trigger OnAfterModify()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XAM', xRec, Rec);
    end;

    trigger OnBeforeDelete()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XBD', xRec, Rec);
    end;

    trigger OnDelete()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XD', xRec, Rec);
    end;

    trigger OnAfterDelete()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XAD', xRec, Rec);
    end;

    trigger OnBeforeRename()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XBR', xRec, Rec);
    end;

    trigger OnRename()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XR', xRec, Rec);
    end;

    trigger OnAfterRename()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XAR', xRec, Rec);
    end;

    procedure ProcDumpExt()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('XP', xRec, Rec);
    end;
}

codeunit 72636 "XOV Acts"
{
    // the act armed for a point, then one snapshot of both records
    procedure Both(Point: Text; var X: Record "XOV Op"; var R: Record "XOV Op")
    var
        Log: Codeunit "XOV Log";
        XCopy: Record "XOV Op";
        RCopy: Record "XOV Op";
    begin
        if Log.ActAt('on') = '' then
            exit;
        case Log.ActAt(Point) of
            'Rec filter':
                R.SetRange(V, 'R');
            'Rec group 2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(V, 'R');
                end;
            'Rec key':
                R.SetCurrentKey(V);
            'Rec descending':
                R.Ascending(false);
            'Rec marked only':
                begin
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
            'Rec Reset':
                R.Reset();
            'xRec filter':
                X.SetRange(V, 'Q');
            'xRec group 2':
                begin
                    X.FilterGroup(2);
                    X.SetRange(V, 'Q');
                end;
            'xRec key':
                X.SetCurrentKey(V);
            'xRec descending':
                X.Ascending(false);
            'xRec mark':
                X.Mark(true);
            'xRec Reset':
                X.Reset();
            'by value':
                ByValue(X, R);
        end;
        XCopy.Copy(X);
        RCopy.Copy(R);
        Log.Snap(Point, X.K + '/' + X.V + ' mark=' + Format(X.Mark()), View(X, XCopy), R.K + '/' + R.V + ' mark=' + Format(R.Mark()), View(R, RCopy));
    end;

    // one record, for a subscriber that has no xRec parameter
    procedure One(Point: Text; var R: Record "XOV Op")
    var
        Log: Codeunit "XOV Log";
        RCopy: Record "XOV Op";
    begin
        if Log.ActAt('on') = '' then
            exit;
        case Log.ActAt(Point) of
            'Rec filter':
                R.SetRange(V, 'R');
            'Rec key':
                R.SetCurrentKey(V);
        end;
        RCopy.Copy(R);
        Log.Snap(Point, 'none', View(R, RCopy), R.K + '/' + R.V + ' mark=' + Format(R.Mark()), View(R, RCopy));
    end;

    // view = filters | group 2 filters | row count | key | ascending | filter group | MarkedOnly
    procedure View(var Row: Record "XOV Op"; var CopyOfRow: Record "XOV Op"): Text
    var
        Rows: Integer;
        Group2: Text;
    begin
        Rows := CopyOfRow.Count();
        CopyOfRow.FilterGroup(2);
        Group2 := CopyOfRow.GetFilters();
        exit(Row.GetFilters() + '|' + Group2 + '|' + Format(Rows) + '|' + Row.CurrentKey() + '|' + Format(Row.Ascending()) + '|' + Format(Row.FilterGroup()) + '|' + Format(Row.MarkedOnly()));
    end;

    // both parameters by value
    local procedure ByValue(X: Record "XOV Op"; R: Record "XOV Op")
    var
        Log: Codeunit "XOV Log";
        XCopy: Record "XOV Op";
        RCopy: Record "XOV Op";
    begin
        XCopy.Copy(X);
        RCopy.Copy(R);
        Log.Line('copies x=' + X.K + '/' + X.V + ' [' + View(X, XCopy) + '] r=' + R.K + '/' + R.V + ' [' + View(R, RCopy) + ']');
        X.SetRange(V, 'Q');
        X.SetCurrentKey(V);
        R.SetRange(V, 'R');
    end;
}

codeunit 72637 "XOV Op Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SBISub(var Rec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.One('SBI', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnAfterInsertEvent', '', false, false)]
    local procedure SAISub(var Rec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.One('SAI', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnBeforeModifyEvent', '', false, false)]
    local procedure SBMSub(var Rec: Record "XOV Op"; var xRec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('SBM', xRec, Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnAfterModifyEvent', '', false, false)]
    local procedure SAMSub(var Rec: Record "XOV Op"; var xRec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('SAM', xRec, Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SBDSub(var Rec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.One('SBD', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SADSub(var Rec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.One('SAD', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnBeforeRenameEvent', '', false, false)]
    local procedure SBRSub(var Rec: Record "XOV Op"; var xRec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('SBR', xRec, Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XOV Op", 'OnAfterRenameEvent', '', false, false)]
    local procedure SARSub(var Rec: Record "XOV Op"; var xRec: Record "XOV Op")
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('SAR', xRec, Rec);
    end;
}

page 72636 "XOV Op Card"
{
    PageType = Card;
    SourceTable = "XOV Op";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(V; Rec.V) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('PO', xRec, Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('PN', xRec, Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('PI', xRec, Rec);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('PM', xRec, Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Acts: Codeunit "XOV Acts";
    begin
        Acts.Both('PG', xRec, Rec);
    end;
}
