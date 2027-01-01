// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 69363, reports 69363-69366 and 69370-69371, reportextensions 69363-69365, test codeunit 69363; the "LT RqBlank" enums of EnumBlankRequestPage.al
// Probe: al-runner issue 12585. A text of spaces typed into an Enum control on a request page that is bound to a record field, an array
// element or a variable of the requestpage section, or that a reportextension adds (over its own or its requestpage section's variable). Record field, array element, requestpage variable and extension control measured on BC 27.5, 28.5 and 29.0 with the same values.
// Result: one, two and ten spaces select the blank member (ordinal 0 or 1000): the control shows ' ' and OnValidate reads the
//   member's ordinal, on every binding.
// BC versions: 27, 28, 29

// local object: the record whose Enum fields the request page shows
table 69363 "LT RqBind Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Choice; Enum "LT RqBlank Ext") { }
        field(3; Large; Enum "LT RqBlank Large") { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: controls bound to fields of a global record
report 69363 "LT RqBind Field"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Choices)
                {
                    field(Ext; Setup.Choice)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Ext=' + Format(Setup.Choice.AsInteger()) + ';';
                        end;
                    }
                    field(Large; Setup.Large)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Large=' + Format(Setup.Large.AsInteger()) + ';';
                        end;
                    }
                    field(Seen; Seen) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        Setup: Record "LT RqBind Setup";
        Seen: Text;

    trigger OnPreReport()
    begin
        Message('%1|%2', Setup.Choice.AsInteger(), Setup.Large.AsInteger());
    end;
}

// local object: controls bound to array elements
report 69364 "LT RqBind Element"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Choices)
                {
                    field(Ext; ExtArr[2])
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Ext=' + Format(ExtArr[2].AsInteger()) + ';';
                        end;
                    }
                    field(Large; LargeArr[2])
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Large=' + Format(LargeArr[2].AsInteger()) + ';';
                        end;
                    }
                    field(Seen; Seen) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        ExtArr: array[2] of Enum "LT RqBlank Ext";
        LargeArr: array[2] of Enum "LT RqBlank Large";
        Seen: Text;

    trigger OnPreReport()
    begin
        Message('%1|%2', ExtArr[2].AsInteger(), LargeArr[2].AsInteger());
    end;
}

// local object: controls bound to variables of the requestpage section
report 69365 "LT RqBind Section"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Choices)
                {
                    field(Ext; ExtVar)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                        end;
                    }
                    field(Large; LargeVar)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                        end;
                    }
                    field(Seen; Seen) { ApplicationArea = All; }
                }
            }
        }

        var
            ExtVar: Enum "LT RqBlank Ext";
            LargeVar: Enum "LT RqBlank Large";
    }

    var
        Seen: Text;
}

// local object: the report the reportextension extends
report 69366 "LT RqBind Base"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Base) { }
            }
        }
    }

    var
        Unused: Boolean;
}

// local object: controls a reportextension adds over its own variables
reportextension 69363 "LT RqBind Ext" extends "LT RqBind Base"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(Choices)
                {
                    field(Ext; ExtVar)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                        end;
                    }
                    field(Large; LargeVar)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                        end;
                    }
                    field(Seen; Seen) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
        LargeVar: Enum "LT RqBlank Large";
        Seen: Text;

    trigger OnPreReport()
    begin
        Message('%1|%2', ExtVar.AsInteger(), LargeVar.AsInteger());
    end;
}

// local object: the report the second reportextension extends
report 69370 "LT RqBind Base Two"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Base) { }
            }
        }
    }

    var
        Unused: Boolean;
}

// local object: controls a reportextension adds over variables of its requestpage section
reportextension 69364 "LT RqBind Ext Section" extends "LT RqBind Base Two"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(Choices)
                {
                    field(Ext; ExtVar)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Ext=' + Format(ExtVar.AsInteger()) + ';';
                        end;
                    }
                    field(Large; LargeVar)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Seen += 'Large=' + Format(LargeVar.AsInteger()) + ';';
                        end;
                    }
                    field(Seen; Seen) { ApplicationArea = All; }
                }
            }
        }

        var
            ExtVar: Enum "LT RqBlank Ext";
            LargeVar: Enum "LT RqBlank Large";
    }

    var
        Seen: Text;
}

// local object: the report the third reportextension extends
report 69371 "LT RqBind Base Three"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Base) { }
            }
        }
    }

    var
        Unused: Boolean;
}

// local object: controls without OnValidate that a reportextension adds directly to the content area
reportextension 69365 "LT RqBind Ext Direct" extends "LT RqBind Base Three"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Ext; ExtVar) { ApplicationArea = All; }
                field(Large; LargeVar) { ApplicationArea = All; }
            }
        }

        var
            LargeVar: Enum "LT RqBlank Large";
    }

    var
        ExtVar: Enum "LT RqBlank Ext";
}

codeunit 69363 "LT RqBind Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: one, two and ten spaces into a record field on a request page select the blank member.
    [Test]
    [HandlerFunctions('RecordFieldHandler,Reads')]
    procedure TestRequestPage_SetValue_SpacesOnRecordField_SelectsBlank()
    begin
        Clear(Observer);
        if not TryRun(Report::"LT RqBind Field") then
            Observer.ObserveError('run');
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Expect('report reads', '0|1000');
        Observer.Verify();
    end;

    // CLAIM: one, two and ten spaces into an array element on a request page select the blank member.
    [Test]
    [HandlerFunctions('ArrayElementHandler,Reads')]
    procedure TestRequestPage_SetValue_SpacesOnArrayElement_SelectsBlank()
    begin
        Clear(Observer);
        if not TryRun(Report::"LT RqBind Element") then
            Observer.ObserveError('run');
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Expect('report reads', '0|1000');
        Observer.Verify();
    end;

    // CLAIM: one, two and ten spaces into a variable of the requestpage section on a request page select the blank member.
    [Test]
    [HandlerFunctions('SectionVariableHandler')]
    procedure TestRequestPage_SetValue_SpacesOnSectionVariable_SelectsBlank()
    begin
        Clear(Observer);
        if not TryRun(Report::"LT RqBind Section") then
            Observer.ObserveError('run');
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: one, two and ten spaces into a control a reportextension adds on a request page select the blank member.
    [Test]
    [HandlerFunctions('ExtensionControlHandler,Reads')]
    procedure TestRequestPage_SetValue_SpacesOnExtensionControl_SelectsBlank()
    begin
        Clear(Observer);
        if not TryRun(Report::"LT RqBind Base") then
            Observer.ObserveError('run');
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Expect('report reads', '0|1000');
        Observer.Verify();
    end;

    // CLAIM: one, two and ten spaces into a control a reportextension adds over a variable of its requestpage section select the blank member.
    [Test]
    [HandlerFunctions('ExtensionSectionHandler')]
    procedure TestRequestPage_SetValue_SpacesOnExtensionSectionVariable_SelectsBlank()
    begin
        Clear(Observer);
        if not TryRun(Report::"LT RqBind Base Two") then
            Observer.ObserveError('run');
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Seen', 'Ext=1;Ext=0;Ext=1;Ext=0;Ext=1;Ext=0;Large=0;Large=1000;Large=0;Large=1000;Large=0;Large=1000;');
        Observer.Verify();
    end;

    // CLAIM: one, two and ten spaces into a control without OnValidate that a reportextension adds directly to the content area select the blank member.
    [Test]
    [HandlerFunctions('ExtensionDirectHandler')]
    procedure TestRequestPage_SetValue_SpacesOnExtensionDirectControl_SelectsBlank()
    begin
        Clear(Observer);
        if not TryRun(Report::"LT RqBind Base Three") then
            Observer.ObserveError('run');
        Observer.Expect('Ext', 'ok[ ];ok[ ];ok[ ];');
        Observer.Expect('Large', 'ok[ ];ok[ ];ok[ ];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RecordFieldHandler(var Page: TestRequestPage "LT RqBind Field")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do begin
            if not TryRecordField(Page, 1, 'First') then
                Got += 'reset!' + GetLastErrorText();
            if TryRecordField(Page, 1, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Ext.Value() + '];';
        end;
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do begin
            if not TryRecordField(Page, 2, 'Alpha') then
                Got += 'reset!' + GetLastErrorText();
            if TryRecordField(Page, 2, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Large.Value() + '];';
        end;
        Observer.Observe('Large', Got);
        Observer.Observe('Seen', Page.Seen.Value());
        Page.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRecordField(var Page: TestRequestPage "LT RqBind Field"; Ctl: Integer; Entry: Text)
    begin
        if Ctl = 1 then
            Page.Ext.SetValue(Entry)
        else
            Page.Large.SetValue(Entry);
    end;

    [RequestPageHandler]
    procedure ArrayElementHandler(var Page: TestRequestPage "LT RqBind Element")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do begin
            if not TryArrayElement(Page, 1, 'First') then
                Got += 'reset!' + GetLastErrorText();
            if TryArrayElement(Page, 1, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Ext.Value() + '];';
        end;
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do begin
            if not TryArrayElement(Page, 2, 'Alpha') then
                Got += 'reset!' + GetLastErrorText();
            if TryArrayElement(Page, 2, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Large.Value() + '];';
        end;
        Observer.Observe('Large', Got);
        Observer.Observe('Seen', Page.Seen.Value());
        Page.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryArrayElement(var Page: TestRequestPage "LT RqBind Element"; Ctl: Integer; Entry: Text)
    begin
        if Ctl = 1 then
            Page.Ext.SetValue(Entry)
        else
            Page.Large.SetValue(Entry);
    end;

    [RequestPageHandler]
    procedure SectionVariableHandler(var Page: TestRequestPage "LT RqBind Section")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do begin
            if not TrySectionVariable(Page, 1, 'First') then
                Got += 'reset!' + GetLastErrorText();
            if TrySectionVariable(Page, 1, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Ext.Value() + '];';
        end;
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do begin
            if not TrySectionVariable(Page, 2, 'Alpha') then
                Got += 'reset!' + GetLastErrorText();
            if TrySectionVariable(Page, 2, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Large.Value() + '];';
        end;
        Observer.Observe('Large', Got);
        Observer.Observe('Seen', Page.Seen.Value());
        Page.OK().Invoke();
    end;

    [TryFunction]
    local procedure TrySectionVariable(var Page: TestRequestPage "LT RqBind Section"; Ctl: Integer; Entry: Text)
    begin
        if Ctl = 1 then
            Page.Ext.SetValue(Entry)
        else
            Page.Large.SetValue(Entry);
    end;

    [RequestPageHandler]
    procedure ExtensionControlHandler(var Page: TestRequestPage "LT RqBind Base")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do begin
            if not TryExtensionControl(Page, 1, 'First') then
                Got += 'reset!' + GetLastErrorText();
            if TryExtensionControl(Page, 1, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Ext.Value() + '];';
        end;
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do begin
            if not TryExtensionControl(Page, 2, 'Alpha') then
                Got += 'reset!' + GetLastErrorText();
            if TryExtensionControl(Page, 2, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Large.Value() + '];';
        end;
        Observer.Observe('Large', Got);
        Observer.Observe('Seen', Page.Seen.Value());
        Page.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryExtensionControl(var Page: TestRequestPage "LT RqBind Base"; Ctl: Integer; Entry: Text)
    begin
        if Ctl = 1 then
            Page.Ext.SetValue(Entry)
        else
            Page.Large.SetValue(Entry);
    end;

    [RequestPageHandler]
    procedure ExtensionSectionHandler(var Page: TestRequestPage "LT RqBind Base Two")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do begin
            if not TryExtensionSection(Page, 1, 'First') then
                Got += 'reset!' + GetLastErrorText();
            if TryExtensionSection(Page, 1, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Ext.Value() + '];';
        end;
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do begin
            if not TryExtensionSection(Page, 2, 'Alpha') then
                Got += 'reset!' + GetLastErrorText();
            if TryExtensionSection(Page, 2, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Large.Value() + '];';
        end;
        Observer.Observe('Large', Got);
        Observer.Observe('Seen', Page.Seen.Value());
        Page.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryExtensionSection(var Page: TestRequestPage "LT RqBind Base Two"; Ctl: Integer; Entry: Text)
    begin
        if Ctl = 1 then
            Page.Ext.SetValue(Entry)
        else
            Page.Large.SetValue(Entry);
    end;

    [RequestPageHandler]
    procedure ExtensionDirectHandler(var Page: TestRequestPage "LT RqBind Base Three")
    var
        Entry: Text;
        Got: Text;
    begin
        Got := '';
        foreach Entry in Entries() do begin
            if not TryExtensionDirect(Page, 1, 'First') then
                Got += 'reset!' + GetLastErrorText();
            if TryExtensionDirect(Page, 1, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Ext.Value() + '];';
        end;
        Observer.Observe('Ext', Got);
        Got := '';
        foreach Entry in Entries() do begin
            if not TryExtensionDirect(Page, 2, 'Alpha') then
                Got += 'reset!' + GetLastErrorText();
            if TryExtensionDirect(Page, 2, Entry) then
                Got += 'ok'
            else
                Got += GetLastErrorCode() + ': ' + GetLastErrorText();
            Got += '[' + Page.Large.Value() + '];';
        end;
        Observer.Observe('Large', Got);
        Page.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryExtensionDirect(var Page: TestRequestPage "LT RqBind Base Three"; Ctl: Integer; Entry: Text)
    begin
        if Ctl = 1 then
            Page.Ext.SetValue(Entry)
        else
            Page.Large.SetValue(Entry);
    end;

    [TryFunction]
    local procedure TryRun(ReportId: Integer)
    begin
        Report.Run(ReportId);
    end;

    [MessageHandler]
    procedure Reads(Message: Text[1024])
    begin
        Observer.Observe('report reads', Message);
    end;

    local procedure Entries() Result: List of [Text]
    begin
        Result.Add(' ');
        Result.Add('  ');
        Result.Add('          ');
    end;
}
