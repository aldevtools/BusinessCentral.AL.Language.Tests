// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): the objects that hold a FilterPageBuilder for FPHHolderKindTests.al and FPHClearHolderTests.al.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80108 "FPH U Holder"
{
    var
        Kept: FilterPageBuilder;

    procedure Name(NewCaption: Text)
    begin
        Kept.PageCaption(NewCaption);
    end;

    procedure Named(): Text
    begin
        exit(Kept.PageCaption());
    end;

    procedure Make()
    var
        Row: Record "W3 Row";
    begin
        Kept.AddTable('Rows', Database::"W3 Row");
        Kept.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..3');
        Kept.SetView('Rows', Row.GetView(false));
    end;

    procedure RunIt(): Boolean
    begin
        exit(Kept.RunModal());
    end;

    procedure ViewIt(): Text
    begin
        exit(Kept.GetView('Rows', false));
    end;

    procedure ClearMine()
    begin
        ClearAll();
    end;
}

page 80096 "FPH U Page"
{
    PageType = Card;

    protected var
        PageFPB: FilterPageBuilder;

    procedure Name(NewCaption: Text)
    begin
        PageFPB.PageCaption(NewCaption);
    end;

    procedure Named(): Text
    begin
        exit(PageFPB.PageCaption());
    end;

    procedure ClearMine()
    begin
        ClearAll();
    end;

    procedure Make()
    var
        Row: Record "W3 Row";
    begin
        PageFPB.AddTable('Rows', Database::"W3 Row");
        PageFPB.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..3');
        PageFPB.SetView('Rows', Row.GetView(false));
    end;

    procedure RunIt(): Boolean
    begin
        exit(PageFPB.RunModal());
    end;

    procedure ViewIt(): Text
    begin
        exit(PageFPB.GetView('Rows', false));
    end;
}

pageextension 80097 "FPH U Page Ext" extends "FPH U Page"
{
    protected var
        ExtFPB: FilterPageBuilder;

    procedure ExtClearAll()
    begin
        ClearAll();
    end;

    procedure ExtFresh()
    var
        Fresh: FilterPageBuilder;
    begin
        PageFPB := Fresh;
    end;

    procedure ExtClear()
    begin
        Clear(PageFPB);
    end;

    procedure ExtSelf()
    begin
        PageFPB := PageFPB;
    end;

    procedure ExtMake()
    var
        Row: Record "W3 Row";
    begin
        ExtFPB.AddTable('Rows', Database::"W3 Row");
        ExtFPB.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..3');
        ExtFPB.SetView('Rows', Row.GetView(false));
    end;

    procedure ExtRun(): Boolean
    begin
        exit(ExtFPB.RunModal());
    end;

    procedure ExtView(): Text
    begin
        exit(ExtFPB.GetView('Rows', false));
    end;
}

pageextension 80101 "FPH U Page Ext 2" extends "FPH U Page"
{
    procedure OtherExtFresh()
    var
        Fresh: FilterPageBuilder;
    begin
        ExtFPB := Fresh;
    end;
}

table 80104 "FPH U Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    protected var
        TabFPB: FilterPageBuilder;

    procedure Name(NewCaption: Text)
    begin
        TabFPB.PageCaption(NewCaption);
    end;

    procedure Named(): Text
    begin
        exit(TabFPB.PageCaption());
    end;

    procedure ClearMine()
    begin
        ClearAll();
    end;

    procedure Make()
    var
        Row: Record "W3 Row";
    begin
        TabFPB.AddTable('Rows', Database::"W3 Row");
        TabFPB.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..3');
        TabFPB.SetView('Rows', Row.GetView(false));
    end;

    procedure RunIt(): Boolean
    begin
        exit(TabFPB.RunModal());
    end;

    procedure ViewIt(): Text
    begin
        exit(TabFPB.GetView('Rows', false));
    end;
}

tableextension 80104 "FPH U Table Ext" extends "FPH U Table"
{
    procedure ExtClearAll()
    begin
        ClearAll();
    end;

    procedure ExtFresh()
    var
        Fresh: FilterPageBuilder;
    begin
        TabFPB := Fresh;
    end;

    procedure ExtClear()
    begin
        Clear(TabFPB);
    end;

    procedure ExtSelf()
    begin
        TabFPB := TabFPB;
    end;
}

report 80091 "FPH U Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    var
        Kept: FilterPageBuilder;

    procedure Name(NewCaption: Text)
    begin
        Kept.PageCaption(NewCaption);
    end;

    procedure Named(): Text
    begin
        exit(Kept.PageCaption());
    end;

    procedure Make()
    var
        Row: Record "W3 Row";
    begin
        Kept.AddTable('Rows', Database::"W3 Row");
        Kept.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..3');
        Kept.SetView('Rows', Row.GetView(false));
    end;

    procedure RunIt(): Boolean
    begin
        exit(Kept.RunModal());
    end;

    procedure ViewIt(): Text
    begin
        exit(Kept.GetView('Rows', false));
    end;

    procedure ClearMine()
    begin
        ClearAll();
    end;
}
