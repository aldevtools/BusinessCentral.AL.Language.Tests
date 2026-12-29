// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); enums 69864-69865, enumextension 69864, reports 69864-69865, test codeunit 69864
// Probe: al-runner issue 12433. A text of spaces typed into an Enum control on a request page, bound to a variable of the report,
// where one member has the caption ' '. Measured on BC 27.5, 28.5 and 29.0 with the same values.
// Result: one space and two spaces select the blank member, whether it is the first member or not: the control shows ' ',
//   OnValidate runs and the report reads the member's ordinal. The same through Report.Run, RunModal on a report variable,
//   Report.RunRequestPage and on the request page of a report with a dataset.
// Not asserted here: a text in a Variant, the empty text, a control over a variable of the requestpage section, over a record
//   field or an array element, a control of a report extension, an XmlPort request page.
// BC versions: 27, 28, 29

// local object: the blank member is first and the enum is extensible, as on the reported report
enum 69864 "LT RqBlank Ext"
{
    Extensible = true;

    value(0; " ") { Caption = ' '; }
    value(1; First) { Caption = 'First'; }
    value(2; Second) { Caption = 'Second'; }
}

// local object: an extension that adds a member to the enum above
enumextension 69864 "LT RqBlank More" extends "LT RqBlank Ext"
{
    value(69864; Third) { Caption = 'Third'; }
}

// local object: the blank member is not the first one
enum 69865 "LT RqBlank Mid"
{
    Extensible = true;

    value(0; First) { Caption = 'First'; }
    value(1; " ") { Caption = ' '; }
    value(2; Second) { Caption = 'Second'; }
}

// local object: request page controls over variables
report 69864 "LT RqBlank Report"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Outer)
                {
                    Caption = 'Outer';

                    group(Inner)
                    {
                        Caption = 'Inner';

                        field(Plain; PlainVar)
                        {
                            ApplicationArea = All;
                            Caption = 'Plain choice';
                            ToolTip = 'Specifies a choice.';
                        }
                        field(Checked; CheckedVar)
                        {
                            ApplicationArea = All;

                            trigger OnValidate()
                            begin
                                Validations += 1;
                            end;
                        }
                    }
                }
                field(Mid; MidVar) { ApplicationArea = All; }
                field(Count; Validations) { ApplicationArea = All; }
            }
        }
    }

    var
        PlainVar: Enum "LT RqBlank Ext";
        CheckedVar: Enum "LT RqBlank Ext";
        MidVar: Enum "LT RqBlank Mid";
        Validations: Integer;

    trigger OnPreReport()
    begin
        Message('%1|%2|%3|%4', PlainVar.AsInteger(), CheckedVar.AsInteger(), MidVar.AsInteger(), Validations);
    end;
}

// local object: the same control on the request page of a report that is not processing only
report 69865 "LT RqBlank Dataset Report"
{
    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(NumberValue; Number) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Plain; PlainVar) { ApplicationArea = All; }
            }
        }
    }

    var
        PlainVar: Enum "LT RqBlank Ext";
}

codeunit 69864 "LT RqBlank Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mode: Text;

    // CLAIM: one space into controls at their start value runs OnValidate and leaves the blank member; a blank that is not the first member is selected.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceSelectsTheBlankMemberFromTheStartValue()
    begin
        Run('start');
        Observer.Expect('before', '[ ][ ][First] 0');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 1');
        Observer.Expect('report reads', '0|0|1|1');
        Observer.Verify();
    end;

    // CLAIM: one space after another member selects the blank member, and the report reads its ordinal.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceReplacesAnotherMemberWithTheBlankOne()
    begin
        Run('changed');
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('report reads', '0|0|1|2');
        Observer.Verify();
    end;

    // CLAIM: two spaces select the blank member as one does.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure TwoSpacesSelectTheBlankMember()
    begin
        Run('two');
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('report reads', '0|0|1|2');
        Observer.Verify();
    end;

    // CLAIM: the same through RunModal on a report variable.
    [Test]
    [HandlerFunctions('Handler,Reads')]
    procedure SpaceSelectsTheBlankMemberUnderRunModal()
    var
        Choices: Report "LT RqBlank Report";
    begin
        Clear(Observer);
        Mode := 'changed';
        Choices.RunModal();
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('report reads', '0|0|1|2');
        Observer.Verify();
    end;

    // CLAIM: RunRequestPage returns the ordinals of the blank members.
    [Test]
    [HandlerFunctions('Handler')]
    procedure RunRequestPageReturnsTheBlankMember()
    var
        Parameters: Text;
    begin
        Clear(Observer);
        Mode := 'changed';
        Parameters := Report.RunRequestPage(Report::"LT RqBlank Report");
        Observer.Observe('returned', Parameters);
        Observer.Expect('before', '[First][First][Second] 1');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('Checked', 'ok');
        Observer.Expect('Mid', 'ok');
        Observer.Expect('after', '[ ][ ][ ] 2');
        Observer.Expect('returned', '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RqBlank Report" id="69864"><Options><Field name="PlainVar">0</Field><Field name="CheckedVar">0</Field><Field name="MidVar">1</Field><Field name="Validations">2</Field></Options></ReportParameters>');
        Observer.Verify();
    end;

    // CLAIM: the same on the request page of a report with a dataset.
    [Test]
    [HandlerFunctions('DatasetHandler')]
    procedure SpaceSelectsTheBlankMemberOnADatasetReport()
    var
        Parameters: Text;
    begin
        Clear(Observer);
        Parameters := Report.RunRequestPage(Report::"LT RqBlank Dataset Report");
        Observer.Observe('returned', Parameters);
        Observer.Expect('before', '[First]');
        Observer.Expect('Plain', 'ok');
        Observer.Expect('after', '[ ]');
        Observer.Expect('returned', '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RqBlank Dataset Report" id="69865"><Options><Field name="PlainVar">0</Field></Options><DataItems><DataItem name="Number">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    local procedure Run(NewMode: Text)
    begin
        Clear(Observer);
        Mode := NewMode;
        Report.Run(Report::"LT RqBlank Report");
    end;

    [RequestPageHandler]
    procedure Handler(var Page: TestRequestPage "LT RqBlank Report")
    var
        Spaces: Text;
    begin
        if Mode <> 'start' then begin
            Page.Plain.SetValue('First');
            Page.Checked.SetValue('First');
            Page.Mid.SetValue('Second');
        end;
        Observer.Observe('before', All(Page));
        if Mode = 'two' then
            Spaces := '  '
        else
            Spaces := ' ';
        if Mode = 'changed' then
            Note('Plain', TrySetLiteral(Page))
        else
            Note('Plain', TrySet(Page, 'Plain', Spaces));
        Note('Checked', TrySet(Page, 'Checked', Spaces));
        Note('Mid', TrySet(Page, 'Mid', Spaces));
        Observer.Observe('after', All(Page));
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure DatasetHandler(var Page: TestRequestPage "LT RqBlank Dataset Report")
    begin
        Page.Plain.SetValue('First');
        Observer.Observe('before', '[' + Page.Plain.Value() + ']');
        if TrySetDataset(Page) then
            Observer.Observe('Plain', 'ok')
        else
            Observer.ObserveError('Plain');
        Observer.Observe('after', '[' + Page.Plain.Value() + ']');
        Page.OK().Invoke();
    end;

    [MessageHandler]
    procedure Reads(Message: Text[1024])
    begin
        Observer.Observe('report reads', Message);
    end;

    [TryFunction]
    local procedure TrySet(var Page: TestRequestPage "LT RqBlank Report"; Control: Text; Input: Text)
    begin
        case Control of
            'Plain':
                Page.Plain.SetValue(Input);
            'Checked':
                Page.Checked.SetValue(Input);
            'Mid':
                Page.Mid.SetValue(Input);
        end;
    end;

    [TryFunction]
    local procedure TrySetLiteral(var Page: TestRequestPage "LT RqBlank Report")
    begin
        Page.Plain.SetValue(' ');
    end;

    [TryFunction]
    local procedure TrySetDataset(var Page: TestRequestPage "LT RqBlank Dataset Report")
    begin
        Page.Plain.SetValue(' ');
    end;

    local procedure Note(Control: Text; Done: Boolean)
    begin
        if Done then
            Observer.Observe(Control, 'ok')
        else
            Observer.ObserveError(Control);
    end;

    local procedure All(var Page: TestRequestPage "LT RqBlank Report"): Text
    begin
        exit('[' + Page.Plain.Value() + '][' + Page.Checked.Value() + '][' + Page.Mid.Value() + '] ' + Page.Count.Value());
    end;
}
