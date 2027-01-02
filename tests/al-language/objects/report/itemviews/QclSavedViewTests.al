// A SaveValues report whose code sets a view on a data item that has not started for the last time yet: the next start of the
// item does not see it. With and without a stored view, with and without the request page. BC 28.5 measured.
codeunit 99873 "QCL Saved View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL Saved Log";
        Narrow: Boolean;

    [Test]
    procedure SavedNew_Earlier_NoPage()
    var
        Rep: Report "QCL Saved Earlier New";
    begin
        Fill();
        State.Clear();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual('pre[|Entry No.];1;2;3;4;', State.GetTrace(), 'earlier item, nothing stored, no request page');
    end;

    [Test]
    [HandlerFunctions('EarlierNewHandler')]
    procedure SavedNew_Earlier_Page()
    var
        Rep: Report "QCL Saved Earlier New";
    begin
        Fill();
        State.Clear();
        Rep.RunModal();
        Assert.AreEqual('pre[|Entry No.];1;2;3;4;', State.GetTrace(), 'earlier item, nothing stored, request page');
    end;

    [Test]
    [HandlerFunctions('EarlierKeptHandler')]
    procedure SavedKept_Earlier_NoPage()
    var
        Rep: Report "QCL Saved Earlier Kept";
    begin
        Fill();
        StoreEarlier();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual('pre[Entry No.: 2..4|Entry No.];2;3;4;', State.GetTrace(), 'earlier item, stored view, no request page');
    end;

    [Test]
    [HandlerFunctions('EarlierKeptHandler')]
    procedure SavedKept_Earlier_Page()
    var
        Rep: Report "QCL Saved Earlier Kept";
    begin
        Fill();
        StoreEarlier();
        Rep.RunModal();
        Assert.AreEqual('pre[Entry No.: 2..4|Entry No.];2;3;4;', State.GetTrace(), 'earlier item, stored view, request page');
    end;

    [Test]
    procedure SavedNew_Nested_NoPage()
    var
        Rep: Report "QCL Saved Nested New";
    begin
        Fill();
        State.Clear();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual('pre1[|Entry No.];3;1;pre2[|Entry No.];1;2;3;4;', State.GetTrace(), 'nested item, nothing stored, no request page');
    end;

    [Test]
    [HandlerFunctions('NestedNewHandler')]
    procedure SavedNew_Nested_Page()
    var
        Rep: Report "QCL Saved Nested New";
    begin
        Fill();
        State.Clear();
        Rep.RunModal();
        Assert.AreEqual('pre1[|Entry No.];3;1;pre2[|Entry No.];1;2;3;4;', State.GetTrace(), 'nested item, nothing stored, request page');
    end;

    [Test]
    [HandlerFunctions('NestedKeptHandler')]
    procedure SavedKept_Nested_NoPage()
    var
        Rep: Report "QCL Saved Nested Kept";
    begin
        Fill();
        StoreNested();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual(
            'pre1[Entry No.: 2..4|Entry No.];3;pre2[Entry No.: 2..4|Entry No.];2;3;4;', State.GetTrace(),
            'nested item, stored view, no request page');
    end;

    [Test]
    [HandlerFunctions('NestedKeptHandler')]
    procedure SavedKept_Nested_Page()
    var
        Rep: Report "QCL Saved Nested Kept";
    begin
        Fill();
        StoreNested();
        Rep.RunModal();
        Assert.AreEqual(
            'pre1[Entry No.: 2..4|Entry No.];3;pre2[Entry No.: 2..4|Entry No.];2;3;4;', State.GetTrace(),
            'nested item, stored view, request page');
    end;

    local procedure Fill()
    var
        Row: Record "QCL Saved Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 4 do begin
            Row."Entry No." := i;
            if i mod 2 = 1 then
                Row.Grp := 'X'
            else
                Row.Grp := 'Y';
            Row.Amount := 10 - i;
            Row.Insert();
        end;
        Commit();
    end;

    // One run whose handler sets a filter and presses OK: it stores the view.
    local procedure StoreEarlier()
    var
        Rep: Report "QCL Saved Earlier Kept";
    begin
        Narrow := true;
        Rep.RunModal();
        Narrow := false;
        State.Clear();
        Commit();
    end;

    local procedure StoreNested()
    var
        Rep: Report "QCL Saved Nested Kept";
    begin
        Narrow := true;
        Rep.RunModal();
        Narrow := false;
        State.Clear();
        Commit();
    end;

    [RequestPageHandler]
    procedure EarlierNewHandler(var Page: TestRequestPage "QCL Saved Earlier New")
    begin
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure EarlierKeptHandler(var Page: TestRequestPage "QCL Saved Earlier Kept")
    begin
        if Narrow then
            Page.Later.SetFilter("Entry No.", '2..4');
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure NestedNewHandler(var Page: TestRequestPage "QCL Saved Nested New")
    begin
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure NestedKeptHandler(var Page: TestRequestPage "QCL Saved Nested Kept")
    begin
        if Narrow then
            Page.Child.SetFilter("Entry No.", '2..4');
        Page.OK().Invoke();
    end;
}
