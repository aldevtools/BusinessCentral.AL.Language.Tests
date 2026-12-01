// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecMsMultiAppsObjects.al (78150-78155); XApp A tables "XA XRM Multi3"
//   (78160) and "XA XRM Multi4" (78161) and the log "XA XRM Log" (78162); table extensions in XApp B (78165-78167), XApp C
//   (78170-78171) and XApp D (78175-78177); Base Application table Standard Text (codes XRM1 to XRM5 only, written inside the tests)
// Probe (al-runner issues 6924, 9180, 9206): what xRec holds in the insert and delete triggers of three and four table extensions
//   from different apps: "XA XRM Multi3" (XApp A) extended by XApp B, XApp D and this app; "XA XRM Multi4" (XApp A) extended by
//   XApp B, C, D and this app; Base Application's Standard Text (a Microsoft table) extended by XApp B, C, D and this app. The log
//   shows the order in which the extensions' OnBeforeInsert, OnInsert, OnAfterInsert (and the delete triggers) and the table's own
//   trigger run, and Rec, xRec, a local procedure's xRec (lp) and a table procedure's xRec (rp) in each. Calls: Insert(true),
//   Insert(), Insert(false), Delete(true), DeleteAll(true); this app's extension writing Rec, assigning xRec := Rec or writing a
//   field of xRec in its OnBefore trigger; subscribers; RecordRef.Insert(true); TestPage.OpenNew.
// BC versions: 27, 28, 29

codeunit 78156 "LT XRM Apps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XRM Log";

    local procedure Start()
    var
        Multi3: Record "XA XRM Multi3";
        Multi4: Record "XA XRM Multi4";
        StdText: Record "Standard Text";
    begin
        Multi3.DeleteAll();
        Multi4.DeleteAll();
        StdText.SetFilter(Code, 'XRM*');
        StdText.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure Seed3(EntryNo: Integer; Serial: Integer; Name: Text[30])
    var
        Row: Record "XA XRM Multi3";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(false);
    end;

    local procedure Seed4(EntryNo: Integer; Serial: Integer; Name: Text[30])
    var
        Row: Record "XA XRM Multi4";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(false);
    end;

    local procedure SeedStd(NewCode: Code[20]; NewDescription: Text[100])
    var
        StdText: Record "Standard Text";
    begin
        StdText.Code := NewCode;
        StdText.Description := NewDescription;
        StdText.Insert(false);
    end;

    [Test]
    procedure Multi3_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi3";
    begin
        Start();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi3_Delete_True_AfterGetAssign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi3";
    begin
        Start();
        Seed3(1, 42, 'A');
        Row.Get(1);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi3_DeleteAll_True_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi3";
    begin
        Start();
        Seed3(1, 10, 'A');
        Seed3(2, 20, 'B');
        Row.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('left', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure Multi3_Insert_True_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi3";
    begin
        Start();
        Log.SetMode('extwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(false);
        ObserveLog(Observer);
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Delete_True_AfterGetAssign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Seed4(1, 42, 'A');
        Row.Get(1);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Delete_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Seed4(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Delete_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Seed4(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Delete(false);
        ObserveLog(Observer);
        Observer.Observe('left', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_DeleteAll_True_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Seed4(1, 10, 'A');
        Seed4(2, 20, 'B');
        Row.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('left', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_DeleteAll_True_NoFilter_More1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.More();
    end;

    [Test]
    procedure Multi4_Insert_True_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('extwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name));
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Delete_True_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Seed4(1, 42, 'A');
        Log.SetMode('extwrite');
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('assign');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_True_ExtAssignsXRecFromRec_More1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.More();
    end;

    [Test]
    procedure Multi4_Insert_True_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('xwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_True_CallerFilter_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('filters');
        Row.SetRange(Serial, 40, 50);
        Row.SetCurrentKey(Name);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_True_CallerFilter_Filters_More1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.More();
    end;

    [Test]
    procedure Multi4_Insert_True_CallerFilter_Filters_More2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.More();
    end;

    [Test]
    procedure Multi4_Insert_True_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        Start();
        RecRef.Open(Database::"XA XRM Multi4");
        RecRef.Init();
        RecRef.Field(1).Value := 1;
        RecRef.Field(2).Value := 42;
        RecRef.Field(3).Value := 'R';
        RecRef.Insert(true);
        RecRef.Close();
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Multi4_Insert_TestPageOpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
        Card: TestPage "LT XRM Multi4 Card";
    begin
        Start();
        Card.OpenNew();
        Card."Entry No.".SetValue(5);
        Card.Serial.SetValue(42);
        Card.Name.SetValue('P');
        Card.Close();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(Row.Get(5)) + ' ' + Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name));
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetSubs(true);
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetSubs(true);
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(StdText.Get('XRM1')));
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetSubs(true);
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(false);
        ObserveLog(Observer);
        Observer.Observe('stored', Format(StdText.Get('XRM1')));
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Delete_True_AfterGetAssign()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        SeedStd('XRM1', 'A');
        StdText.Get('XRM1');
        StdText.Description := 'CHG';
        StdText.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Delete_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        SeedStd('XRM1', 'A');
        Log.SetSubs(true);
        StdText.Get('XRM1');
        StdText.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Delete_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        SeedStd('XRM1', 'A');
        Log.SetSubs(true);
        StdText.Get('XRM1');
        StdText.Delete();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(StdText.Get('XRM1')));
        Observer.Finish();
    end;

    [Test]
    procedure StdText_DeleteAll_True_SetFilter()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        SeedStd('XRM1', 'A');
        SeedStd('XRM2', 'B');
        StdText.SetFilter(Code, 'XRM*');
        StdText.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('left', Format(StdText.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure StdText_DeleteAll_True_SetFilter_More1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.More();
    end;

    [Test]
    procedure StdText_Insert_True_ExtWritesDescription()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetMode('extwrite');
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', StdText.Code + '/' + StdText.Description);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Delete_True_ExtWritesDescription()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        SeedStd('XRM1', 'A');
        Log.SetMode('extwrite');
        StdText.Get('XRM1');
        StdText.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetMode('assign');
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Delete_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        SeedStd('XRM1', 'A');
        Log.SetMode('assign');
        StdText.Get('XRM1');
        Log.SetRef(StdText.SystemId);
        StdText.Description := 'CHG';
        StdText.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_True_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetMode('xwrite');
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_True_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
        RecRef: RecordRef;
    begin
        Start();
        RecRef.Open(Database::"Standard Text");
        RecRef.Init();
        RecRef.Field(StdText.FieldNo(Code)).Value := 'XRM1';
        RecRef.Field(StdText.FieldNo(Description)).Value := 'R';
        RecRef.Insert(true);
        RecRef.Close();
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure StdText_Insert_TestPageOpenNew()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
        Card: TestPage "LT XRM StdText Card";
    begin
        Start();
        Card.OpenNew();
        Card."Code".SetValue('XRM5');
        Card.Description.SetValue('P');
        Card.Close();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(StdText.Get('XRM5')) + ' ' + StdText.Code + '/' + StdText.Description);
        Observer.Finish();
    end;
}
