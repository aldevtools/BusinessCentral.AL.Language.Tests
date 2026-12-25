// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-discoverability
// Scope: in-scope
//
// Which "Global Triggers" events the save of a card page, and a list page modify saved by Next, raise, and what RecRef and
// xRecRef carry. A list page insert is not measured.
//
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the trigger, subscriber and page shapes are under test, and the tests commit

page 84300 "REP GT Card A"
{
    PageType = Card;
    SourceTable = "REP GT Row A";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

page 84301 "REP GT List A"
{
    PageType = List;
    SourceTable = "REP GT Row A";
    ApplicationArea = All;
    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } } }
}

page 84302 "REP GT Card B"
{
    PageType = Card;
    SourceTable = "REP GT Row B";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

page 84303 "REP GT List B"
{
    PageType = List;
    SourceTable = "REP GT Row B";
    ApplicationArea = All;
    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } } }
}

page 84304 "REP GT Card C"
{
    PageType = Card;
    SourceTable = "REP GT Row C";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

page 84305 "REP GT List C"
{
    PageType = List;
    SourceTable = "REP GT Row C";
    ApplicationArea = All;
    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } } }
}

page 84306 "REP GT Card D"
{
    PageType = Card;
    SourceTable = "REP GT Row D";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

page 84307 "REP GT Card E"
{
    PageType = Card;
    SourceTable = "REP GT Row E";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

page 84308 "REP GT Card F"
{
    PageType = Card;
    SourceTable = "REP GT Row F";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

page 84309 "REP GT Card G"
{
    PageType = Card;
    SourceTable = "REP GT Row G";
    ApplicationArea = All;
    layout { area(Content) { field(IdCtl; Rec.Id) { } field(NameCtl; Rec.Name) { } } }
    actions { area(Processing) {
        action(SaveIt) { trigger OnAction() begin CurrPage.SaveRecord(); end; }
        action(ModifyIt) { trigger OnAction() begin Rec.Name := 'bycode'; Rec.Modify(true); end; }
    } }
}

codeunit 84311 "REP GT Card Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP GT Log";

    [Test]
    procedure Mask15_DbEvents_SetClose()
    var
        R: Record "REP GT Row A";
        P: TestPage "REP GT Card A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/0; rows 1/typed/0 2/two/0 ', S, 'Mask15_DbEvents_SetClose');
    end;

    [Test]
    procedure Mask15_DbEvents_SetSaveAction()
    var
        R: Record "REP GT Row A";
        P: TestPage "REP GT Card A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.SaveIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/0; act; rows 1/typed/0 2/two/0 ', S, 'Mask15_DbEvents_SetSaveAction');
    end;

    [Test]
    procedure Mask15_DbEvents_ModifyAction()
    var
        R: Record "REP GT Row A";
        P: TestPage "REP GT Card A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.ModifyIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tM bycode was bycode; DM 1/bycode/0; act; rows 1/bycode/0 2/two/0 ', S, 'Mask15_DbEvents_ModifyAction');
    end;

    [Test]
    procedure Mask15_DbEvents_NewClose()
    var
        R: Record "REP GT Row A";
        P: TestPage "REP GT Card A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenNew(); P.IdCtl.SetValue(3); P.NameCtl.SetValue('new'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tI ; GI 3//0; DI 3//0; set; tM new was ; GM 3/new/0 was 3//0; DM 3/new/0; rows 1/one/0 2/two/0 3/new/0 ', S, 'Mask15_DbEvents_NewClose');
    end;

    [Test]
    procedure Mask15_SetClose()
    var
        R: Record "REP GT Row B";
        P: TestPage "REP GT Card B";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; rows 1/typed/0 2/two/0 ', S, 'Mask15_SetClose');
    end;

    [Test]
    procedure Mask15_SetSaveAction()
    var
        R: Record "REP GT Row B";
        P: TestPage "REP GT Card B";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.SaveIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; act; rows 1/typed/0 2/two/0 ', S, 'Mask15_SetSaveAction');
    end;

    [Test]
    procedure Mask15_ModifyAction()
    var
        R: Record "REP GT Row B";
        P: TestPage "REP GT Card B";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.ModifyIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tM bycode was bycode; act; rows 1/bycode/0 2/two/0 ', S, 'Mask15_ModifyAction');
    end;

    [Test]
    procedure Mask15_NewClose()
    var
        R: Record "REP GT Row B";
        P: TestPage "REP GT Card B";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenNew(); P.IdCtl.SetValue(3); P.NameCtl.SetValue('new'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tI ; GI 3//0; set; tM new was ; GM 3/new/0 was 3//0; rows 1/one/0 2/two/0 3/new/0 ', S, 'Mask15_NewClose');
    end;

    [Test]
    procedure DbEventsOnly_SetClose()
    var
        R: Record "REP GT Row C";
        P: TestPage "REP GT Card C";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; DM 1/typed/0; rows 1/typed/0 2/two/0 ', S, 'DbEventsOnly_SetClose');
    end;

    [Test]
    procedure DbEventsOnly_SetSaveAction()
    var
        R: Record "REP GT Row C";
        P: TestPage "REP GT Card C";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.SaveIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; DM 1/typed/0; act; rows 1/typed/0 2/two/0 ', S, 'DbEventsOnly_SetSaveAction');
    end;

    [Test]
    procedure DbEventsOnly_ModifyAction()
    var
        R: Record "REP GT Row C";
        P: TestPage "REP GT Card C";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.ModifyIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tM bycode was bycode; DM 1/bycode/0; act; rows 1/bycode/0 2/two/0 ', S, 'DbEventsOnly_ModifyAction');
    end;

    [Test]
    procedure DbEventsOnly_NewClose()
    var
        R: Record "REP GT Row C";
        P: TestPage "REP GT Card C";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenNew(); P.IdCtl.SetValue(3); P.NameCtl.SetValue('new'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tI ; DI 3//0; set; tM new was ; DM 3/new/0; rows 1/one/0 2/two/0 3/new/0 ', S, 'DbEventsOnly_NewClose');
    end;

    [Test]
    procedure Mask2_SetClose()
    var
        R: Record "REP GT Row D";
        P: TestPage "REP GT Card D";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; rows 1/typed/0 2/two/0 ', S, 'Mask2_SetClose');
    end;

    [Test]
    procedure Mask2_SetSaveAction()
    var
        R: Record "REP GT Row D";
        P: TestPage "REP GT Card D";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.SaveIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; act; rows 1/typed/0 2/two/0 ', S, 'Mask2_SetSaveAction');
    end;

    [Test]
    procedure Mask2_ModifyAction()
    var
        R: Record "REP GT Row D";
        P: TestPage "REP GT Card D";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.ModifyIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tM bycode was bycode; act; rows 1/bycode/0 2/two/0 ', S, 'Mask2_ModifyAction');
    end;

    [Test]
    procedure Mask2_NewClose()
    var
        R: Record "REP GT Row D";
        P: TestPage "REP GT Card D";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenNew(); P.IdCtl.SetValue(3); P.NameCtl.SetValue('new'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tI ; set; tM new was ; GM 3/new/0 was 3//0; rows 1/one/0 2/two/0 3/new/0 ', S, 'Mask2_NewClose');
    end;

    [Test]
    procedure Mask1_SetClose()
    var
        R: Record "REP GT Row E";
        P: TestPage "REP GT Card E";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; rows 1/typed/0 2/two/0 ', S, 'Mask1_SetClose');
    end;

    [Test]
    procedure Mask1_SetSaveAction()
    var
        R: Record "REP GT Row E";
        P: TestPage "REP GT Card E";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.SaveIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; act; rows 1/typed/0 2/two/0 ', S, 'Mask1_SetSaveAction');
    end;

    [Test]
    procedure Mask1_ModifyAction()
    var
        R: Record "REP GT Row E";
        P: TestPage "REP GT Card E";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.ModifyIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tM bycode was bycode; act; rows 1/bycode/0 2/two/0 ', S, 'Mask1_ModifyAction');
    end;

    [Test]
    procedure Mask1_NewClose()
    var
        R: Record "REP GT Row E";
        P: TestPage "REP GT Card E";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenNew(); P.IdCtl.SetValue(3); P.NameCtl.SetValue('new'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tI ; GI 3//0; set; tM new was ; rows 1/one/0 2/two/0 3/new/0 ', S, 'Mask1_NewClose');
    end;

    [Test]
    procedure SubscriberChangesRecRef_SetClose()
    var
        R: Record "REP GT Row F";
        P: TestPage "REP GT Card F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/7; rows 1/typed/7 2/two/0 ', S, 'SubscriberChangesRecRef_SetClose');
    end;

    [Test]
    procedure SubscriberChangesRecRef_SetSaveAction()
    var
        R: Record "REP GT Row F";
        P: TestPage "REP GT Card F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); P.SaveIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/7; act; rows 1/typed/7 2/two/0 ', S, 'SubscriberChangesRecRef_SetSaveAction');
    end;

    [Test]
    procedure SubscriberChangesRecRef_ModifyAction()
    var
        R: Record "REP GT Row F";
        P: TestPage "REP GT Card F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.ModifyIt.Invoke(); Log.Add('act'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tM bycode was bycode; DM 1/bycode/0; act; rows 1/bycode/0 2/two/0 ', S, 'SubscriberChangesRecRef_ModifyAction');
    end;

    [Test]
    procedure SubscriberChangesRecRef_NewClose()
    var
        R: Record "REP GT Row F";
        P: TestPage "REP GT Card F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenNew(); P.IdCtl.SetValue(3); P.NameCtl.SetValue('new'); Log.Add('set'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('tI ; GI 3//0; DI 3//0; set; tM new was ; GM 3/new/0 was 3//0; DM 3/new/7; rows 1/one/0 2/two/0 3/new/7 ', S, 'SubscriberChangesRecRef_NewClose');
    end;

    [Test]
    procedure SubscriberErrors_SetClose()
    var
        R: Record "REP GT Row G";
        P: TestPage "REP GT Card G";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.GoToKey(1); P.NameCtl.SetValue('typed'); Log.Add('set'); asserterror P.Close(); Log.Add(GetLastErrorText());
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; gm stops; rows 1/one/0 2/two/0 ', S, 'SubscriberErrors_SetClose');
    end;
}

codeunit 84312 "REP GT List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP GT Log";

    [Test]
    procedure Mask15_DbEvents_SetNext()
    var
        R: Record "REP GT Row A";
        P: TestPage "REP GT List A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.First(); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Next(); Log.Add('next'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/0; next; rows 1/typed/0 2/two/0 ', S, 'Mask15_DbEvents_SetNext');
    end;

    [Test]
    procedure Mask15_SetNext()
    var
        R: Record "REP GT Row B";
        P: TestPage "REP GT List B";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.First(); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Next(); Log.Add('next'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; next; rows 1/typed/0 2/two/0 ', S, 'Mask15_SetNext');
    end;

    [Test]
    procedure DbEventsOnly_SetNext()
    var
        R: Record "REP GT Row C";
        P: TestPage "REP GT List C";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        P.OpenEdit(); P.First(); P.NameCtl.SetValue('typed'); Log.Add('set'); P.Next(); Log.Add('next'); P.Close();
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; DM 1/typed/0; next; rows 1/typed/0 2/two/0 ', S, 'DbEventsOnly_SetNext');
    end;
}
