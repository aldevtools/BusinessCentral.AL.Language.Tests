// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: objects of CapSelfReadFixtures.al
// Probe: what a caption reader returns when the CaptionClass subscriber reads the same caption with Rec.FieldCaption (aldevtools/BusinessCentral.AL.Runner#8329).
// Not asserted: with FieldRef.Caption as the inner read (behind Rec.FieldCaption or FieldRef.Caption) the recursion did not stop by itself; only the subscriber's own depth limit ended it.
// Not measured: a TestPage with FieldRef.Caption inside, OnResolveCaptionClass as the subscriber, real BC without a depth limit.
// BC versions: 27, 28, 29

codeunit 55219 "Test CaptionClass Self Read"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";
        Log: Codeunit "LT CSR Log";

    [Test]
    procedure FieldCaptionReadingItselfReturnsPlainCaptionInside()
    var
        Row: Record "LT CSR Rec";
    begin
        Log.Take();
        Assert.AreEqual('Sub(Value)', Row.FieldCaption("Value"), 'first read');
        Assert.AreEqual('[sub 55218,SELF1 inner=Value]', Log.Take(), 'subscriber calls of the first read');
        Assert.AreEqual('Sub(Value)', Row.FieldCaption("Value"), 'second read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the second read');
    end;

    [Test]
    procedure FieldRefCaptionDoesNotGuardTheInnerFieldCaption()
    var
        RowRef: RecordRef;
    begin
        Log.Take();
        RowRef.Open(Database::"LT CSR FieldRef");
        Assert.AreEqual('Sub(Sub(Value))', RowRef.Field(2).Caption(), 'first read');
        Assert.AreEqual('[sub 55218,SELF2 inner=Value][sub 55218,SELF2 inner=Sub(Value)]', Log.Take(), 'subscriber calls of the first read');
        Assert.AreEqual('Sub(Sub(Value))', RowRef.Field(2).Caption(), 'second read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the second read');
    end;

    [Test]
    procedure TestPageFieldCaptionResolvesAtOpenWithoutTheGuard()
    var
        CaptionPage: TestPage "LT CSR Page";
    begin
        Log.Take();
        CaptionPage.OpenView();
        Assert.AreEqual('[sub 55218,SELF3 inner=Value][sub 55218,SELF3 inner=Sub(Value)]', Log.Take(), 'subscriber calls of the page open');
        Assert.AreEqual('Sub(Sub(Value))', CaptionPage.V.Caption(), 'first read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the first read');
        Assert.AreEqual('Sub(Sub(Value))', CaptionPage.V.Caption(), 'second read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the second read');
    end;

    [Test]
    procedure FieldTableDoesNotResolveCaptionClass()
    var
        FieldRow: Record "Field";
        Row: Record "LT CSR FieldTable";
    begin
        Log.Take();
        FieldRow.Get(Database::"LT CSR FieldTable", 2);
        Assert.AreEqual('Value', FieldRow."Field Caption", 'first read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the first read');
        FieldRow.Get(Database::"LT CSR FieldTable", 2);
        Assert.AreEqual('Value', FieldRow."Field Caption", 'second read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the second read');
        Assert.AreEqual('Sub(Value)', Row.FieldCaption("Value"), 'Rec.FieldCaption afterwards');
        Assert.AreEqual('[sub 55218,SELF4 inner=Value]', Log.Take(), 'subscriber calls of Rec.FieldCaption');
    end;

    [Test]
    procedure SubscriberThatReadsNoCaptionRunsOnce()
    var
        Row: Record "LT CSR Plain";
    begin
        Log.Take();
        Assert.AreEqual('Sub(plain)', Row.FieldCaption("Value"), 'first read');
        Assert.AreEqual('[sub 55218,PLAIN inner=plain]', Log.Take(), 'subscriber calls of the first read');
        Assert.AreEqual('Sub(plain)', Row.FieldCaption("Value"), 'second read');
        Assert.AreEqual('', Log.Take(), 'subscriber calls of the second read');
    end;

    [Test]
    procedure TwoFieldsReadingEachOtherStopAtTheFirstRepeat()
    var
        Row: Record "LT CSR Cycle";
    begin
        Log.Take();
        Assert.AreEqual('Sub(Sub(Value))', Row.FieldCaption("Value"), 'first read');
        Assert.AreEqual('[sub 55218,CYC_B inner=Value][sub 55218,CYC_A inner=Sub(Value)]', Log.Take(), 'subscriber calls of the first read');
    end;
}
