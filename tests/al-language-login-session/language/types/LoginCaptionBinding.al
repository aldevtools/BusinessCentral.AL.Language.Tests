// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own log and OnResolveCaptionClass subscriber 80925 (SingleInstance, used only by test codeunit
//   80932), manual subscriber 80926, login binder 80927, tables and pages 80928-80931.
// local object: the login binding and the CaptionClass expression are the thing under test (standing rule 2).
// Why this app: the binder's OnAfterLogin subscriber binds a manual OnResolveCaptionClass subscriber in every session of the CI job that
//   publishes it. Only test-login-session publishes this app, so the own-area pin (codeunit 62409, OwnArea_Issue7410_Card_LiteralCaptionReadTwice) keeps its session.
// Probe (review of al-runner PR 10286, finding M1): the pin's session has one manual binding left by the login, Base Application's
//   "API - Upd. Ref. Fields Binder" (table events). Here a SingleInstance binder of this app, shaped like that binder, binds at login a
//   manual subscriber of OnResolveCaptionClass that answers areas MLCM* and logs every MLC* area. Each test changes one fact:
//   A: the login's subscriber answers the field's area. B: it is called but does not answer (the static subscriber answers).
//   C: the test unbinds the login's subscriber and clears the binder's instance before the open. D: as C, then the test binds a new
//   instance of the same codeunit (al-runner PR 10286 finding H3: a new binding after the login's one is gone).
//   Per test: the binder's state (login runs, BindSubscription result), the open, Caption() twice, Close, FieldCaption of the shown field
//   and of the field without a control. Each event call is logged as (st:area|expr) for the static subscriber and
//   (m:area|expr|Resolved on entry) for the manual one.
// Facts: the login ran once and the binding was live at the start of every test, also of D after C unbound it in the test before.
//   The open raises OnResolveCaptionClass once per field and per live subscriber, the static one first; Caption(), Close and
//   FieldCaption raise nothing. The login's subscriber answers like a test-bound one (A); not answering, it is still called with
//   Resolved true (B). Unbound, it is not called and the unclaimed caption is the class text itself (C).
// Measured on BC 27.5, 28.5 and 29.0 (standalone app, local observe), 2026-12-04.
// BC versions: 27 - 29

codeunit 80925 "MLC Cap Log"
{
    SingleInstance = true;

    var
        Calls: Text;

    procedure Add(Entry: Text)
    begin
        Calls += Entry;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Calls;
        Calls := '';
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    // The static resolver: logs every MLC* area, answers MLCC* with R[expr].
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if not CaptionArea.StartsWith('MLC') then
            exit;
        Calls += '(st:' + CaptionArea + '|' + CaptionExpr + ')';
        if CaptionArea.StartsWith('MLCC') then begin
            Caption := 'R[' + CaptionExpr + ']';
            Resolved := true;
        end;
    end;
}

// The manual caption subscriber the login binds: answers MLCM* with M[expr], logs every MLC* area.
codeunit 80926 "MLC Cap Login Sub"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "MLC Cap Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if not CaptionArea.StartsWith('MLC') then
            exit;
        Log.Add('(m:' + CaptionArea + '|' + CaptionExpr + '|' + Format(Resolved) + ')');
        if CaptionArea.StartsWith('MLCM') then begin
            Caption := 'M[' + CaptionExpr + ']';
            Resolved := true;
        end;
    end;
}

// The login binder, shaped like Base Application's "API - Upd. Ref. Fields Binder": SingleInstance, binds a held instance at login.
codeunit 80927 "MLC Login Binder"
{
    SingleInstance = true;

    var
        Held: Codeunit "MLC Cap Login Sub";
        LoginRuns: Integer;
        BoundAtLogin: Boolean;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure BindAtLogin()
    begin
        LoginRuns += 1;
        BoundAtLogin := BindSubscription(Held);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('logins %1 bound %2', LoginRuns, BoundAtLogin));
    end;

    procedure UnbindAndClear(): Boolean
    var
        Ok: Boolean;
    begin
        Ok := UnbindSubscription(Held);
        Clear(Held);
        exit(Ok);
    end;
}

table 80928 "MLC Cap Row A"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'MLCMA,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'MLCMAN,2,1'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 80928 "MLC Cap Card A"
{
    PageType = Card;
    SourceTable = "MLC Cap Row A";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 80929 "MLC Cap Row B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'MLCCB,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'MLCCBN,2,1'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 80929 "MLC Cap Card B"
{
    PageType = Card;
    SourceTable = "MLC Cap Row B";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 80930 "MLC Cap Row C"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'MLCMC,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'MLCMCN,2,1'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 80930 "MLC Cap Card C"
{
    PageType = Card;
    SourceTable = "MLC Cap Row C";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

table 80931 "MLC Cap Row D"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'MLCMD,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'MLCMDN,2,1'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 80931 "MLC Cap Card D"
{
    PageType = Card;
    SourceTable = "MLC Cap Row D";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

codeunit 80932 "MLC Login Bound Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "MLC Cap Log";
        Binder: Codeunit "MLC Login Binder";

    [Test]
    procedure LoginBind_A_LoginSubscriberAnswers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MLC Cap Row A";
        Card: TestPage "MLC Cap Card A";
        Own: Codeunit "MLC Cap Login Sub";
        Got: Text;
    begin
        Observer.Observe('binder', Binder.State());
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('first', '[' + Got + '] ' + Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('second', '[' + Got + '] ' + Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Got := Row.FieldCaption("Dimension 1");
        Observer.Observe('FieldCaption', '[' + Got + '] ' + Log.Take());
        Got := Row.FieldCaption("Not Shown");
        Observer.Observe('not shown', '[' + Got + '] ' + Log.Take());
        Observer.Expect('binder', 'logins 1 bound Yes');
        Observer.Expect('open', '(st:MLCMA|2,1)(m:MLCMA|2,1|No)(st:MLCMAN|2,1)(m:MLCMAN|2,1|No)');
        Observer.Expect('first', '[M[2,1]] none');
        Observer.Expect('second', '[M[2,1]] none');
        Observer.Expect('close', 'none');
        Observer.Expect('FieldCaption', '[M[2,1]] none');
        Observer.Expect('not shown', '[M[2,1]] none');
        Observer.Verify();
    end;

    [Test]
    procedure LoginBind_B_LoginSubscriberDoesNotAnswer()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MLC Cap Row B";
        Card: TestPage "MLC Cap Card B";
        Own: Codeunit "MLC Cap Login Sub";
        Got: Text;
    begin
        Observer.Observe('binder', Binder.State());
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('first', '[' + Got + '] ' + Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('second', '[' + Got + '] ' + Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Got := Row.FieldCaption("Dimension 1");
        Observer.Observe('FieldCaption', '[' + Got + '] ' + Log.Take());
        Got := Row.FieldCaption("Not Shown");
        Observer.Observe('not shown', '[' + Got + '] ' + Log.Take());
        Observer.Expect('binder', 'logins 1 bound Yes');
        Observer.Expect('open', '(st:MLCCB|2,1)(m:MLCCB|2,1|Yes)(st:MLCCBN|2,1)(m:MLCCBN|2,1|Yes)');
        Observer.Expect('first', '[R[2,1]] none');
        Observer.Expect('second', '[R[2,1]] none');
        Observer.Expect('close', 'none');
        Observer.Expect('FieldCaption', '[R[2,1]] none');
        Observer.Expect('not shown', '[R[2,1]] none');
        Observer.Verify();
    end;

    [Test]
    procedure LoginBind_C_LoginSubscriberUnbound()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MLC Cap Row C";
        Card: TestPage "MLC Cap Card C";
        Own: Codeunit "MLC Cap Login Sub";
        Got: Text;
    begin
        Observer.Observe('binder', Binder.State());
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Observer.Observe('unbind', Format(Binder.UnbindAndClear()));
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('first', '[' + Got + '] ' + Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('second', '[' + Got + '] ' + Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Got := Row.FieldCaption("Dimension 1");
        Observer.Observe('FieldCaption', '[' + Got + '] ' + Log.Take());
        Got := Row.FieldCaption("Not Shown");
        Observer.Observe('not shown', '[' + Got + '] ' + Log.Take());
        Observer.Expect('binder', 'logins 1 bound Yes');
        Observer.Expect('unbind', 'Yes');
        Observer.Expect('open', '(st:MLCMC|2,1)(st:MLCMCN|2,1)');
        Observer.Expect('first', '[MLCMC,2,1] none');
        Observer.Expect('second', '[MLCMC,2,1] none');
        Observer.Expect('close', 'none');
        Observer.Expect('FieldCaption', '[MLCMC,2,1] none');
        Observer.Expect('not shown', '[MLCMCN,2,1] none');
        Observer.Verify();
    end;

    [Test]
    procedure LoginBind_D_UnboundThenNewInstanceBound()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MLC Cap Row D";
        Card: TestPage "MLC Cap Card D";
        Own: Codeunit "MLC Cap Login Sub";
        Got: Text;
    begin
        Observer.Observe('binder', Binder.State());
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Observer.Observe('unbind', Format(Binder.UnbindAndClear()));
        Observer.Observe('bind own', Format(BindSubscription(Own)));
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('first', '[' + Got + '] ' + Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('second', '[' + Got + '] ' + Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Got := Row.FieldCaption("Dimension 1");
        Observer.Observe('FieldCaption', '[' + Got + '] ' + Log.Take());
        Got := Row.FieldCaption("Not Shown");
        Observer.Observe('not shown', '[' + Got + '] ' + Log.Take());
        Observer.Expect('binder', 'logins 1 bound Yes');
        Observer.Expect('unbind', 'Yes');
        Observer.Expect('bind own', 'Yes');
        Observer.Expect('open', '(st:MLCMD|2,1)(m:MLCMD|2,1|No)(st:MLCMDN|2,1)(m:MLCMDN|2,1|No)');
        Observer.Expect('first', '[M[2,1]] none');
        Observer.Expect('second', '[M[2,1]] none');
        Observer.Expect('close', 'none');
        Observer.Expect('FieldCaption', '[M[2,1]] none');
        Observer.Expect('not shown', '[M[2,1]] none');
        Observer.Verify();
    end;
}
