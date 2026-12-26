// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: reports 97263 - 97269 of RxRvwRequestFixtures.al; tables, enums and codeunit RX Rvw Lib (96895) of RxRvwFixtures.al; Probe Observer
// Probe (al-runner issue 6924): the e-mail body after a save of a report whose request page declares control or action triggers or a
//   SourceTable. A save shows no request page. The body holds the static colors of the layout in their order: replaced means
//   rgba(1,2,3,1) came back as rgb(1, 2, 3) and rgba(7, 8, 9, 1.0) as rgb(7, 8, 9).
// BC versions: 27 - 29

codeunit 97263 "RX Rvw Request Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "RX Rvw Lib";

    [Test]
    procedure Validate_Used_BodyReplaced()
    // CLAIM: a request page field with OnValidate: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Validate", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Validate_SelectionsForm_BodyReplaced()
    // CLAIM: a request page field with OnValidate: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Validate", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Lookup_Used_BodyReplaced()
    // CLAIM: a request page field with OnLookup: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Lookup", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Lookup_SelectionsForm_BodyReplaced()
    // CLAIM: a request page field with OnLookup: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Lookup", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure AssistEdit_Used_BodyReplaced()
    // CLAIM: a request page field with OnAssistEdit: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ AssistEdit", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure AssistEdit_SelectionsForm_BodyReplaced()
    // CLAIM: a request page field with OnAssistEdit: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ AssistEdit", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure DrillDown_Used_BodyReplaced()
    // CLAIM: a request page field with OnDrillDown: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ DrillDown", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure DrillDown_SelectionsForm_BodyReplaced()
    // CLAIM: a request page field with OnDrillDown: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ DrillDown", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Action_Used_BodyReplaced()
    // CLAIM: a request page action with OnAction: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Action", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Action_SelectionsForm_BodyReplaced()
    // CLAIM: a request page action with OnAction: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Action", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Source_Used_BodyReplaced()
    // CLAIM: a request page with SourceTable and OnOpenPage: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Source", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure Source_SelectionsForm_BodyReplaced()
    // CLAIM: a request page with SourceTable and OnOpenPage: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ Source", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure SourceOnly_Used_BodyReplaced()
    // CLAIM: a request page with SourceTable and no trigger: saved as Html with the answer used, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ SourceOnly", "RX Rvw Form"::UsedPlain, "RX Rvw Temp"::None,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    [Test]
    procedure SourceOnly_SelectionsForm_BodyReplaced()
    // CLAIM: a request page with SourceTable and no trigger: saved as Html as a statement with a filtered RecordRef after an empty temporary selection, the e-mail body holds the static colors with the two replaceable ones replaced.
    begin
        CheckBody(Report::"RX Rvw RQ SourceOnly", "RX Rvw Form"::StatementRecord, "RX Rvw Temp"::EmptySelection,
          'rgb(1, 2, 3)|rgba(4,5,6,0.5)|rgb(7, 8, 9)|rgb(1, 2, 3)');
    end;

    local procedure CheckBody(ReportId: Integer; Form: Enum "RX Rvw Form"; Temp: Enum "RX Rvw Temp"; Colors: Text)
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Got: Text;
    begin
        Lib.Rows(2);
        Lib.Cleanup(ReportId);
        Lib.SetTemp(ReportId, Temp.AsInteger());
        Lib.Save(ReportId, Form.AsInteger(), "RX Rvw Rec"::HeadFiltered.AsInteger(), TempBlob);
        Got := Lib.Body(TempBlob);
        Lib.Cleanup(ReportId);
        Observer.Observe('colors', Lib.Colors(Got));
        Observer.Observe('ends with </html>', Format(Got.TrimEnd().EndsWith('</html>'), 0, 9));
        Observer.Expect('colors', Colors);
        Observer.Expect('ends with </html>', 'true');
        Observer.Verify();
    end;
}
