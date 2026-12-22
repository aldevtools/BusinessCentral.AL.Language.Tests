// Runs test codeunits in a web-service session: the session of the ODataV4 unbound action LTWSTestRunner_RunTests (WebServices.xml).
// Used by .github/scripts/run-webservice-tests.sh (job "BC WebService" of ci.yml) for the apps whose tests must run without a client:
// tests/al-language-webservice-probe, tests/al-language-webservice-geturl and tests/al-language-isolation-probe.
// Not a test codeunit, and holds no test.
codeunit 97892 "LT WS Test Runner"
{
    // Builds the test suite LTWS of the test codeunits in CodeunitFilter (for example '97883|97898') and runs it through the test runner
    // codeunit testRunnerId (130450 "Test Runner - Isol. Codeunit", or 61300 of the isolation-probe app, the same runner with
    // TestIsolation = Function), which runs each test codeunit through codeunit 130454 "Test Runner - Mgt". Returns a JSON array
    // with one object per test method: codeunit (id), method, result (Success, Failure or Skipped as the suite line has it) and error
    // (the full error text of a failure).
    procedure RunTests(codeunitFilter: Text; testRunnerId: Integer): Text
    var
        ALTestSuite: Record "AL Test Suite";
        TestMethodLine: Record "Test Method Line";
        TestSuiteMgt: Codeunit "Test Suite Mgt.";
        SuiteName: Code[10];
        Results: JsonArray;
        Line: JsonObject;
        Answer: Text;
    begin
        SuiteName := 'LTWS';
        if ALTestSuite.Get(SuiteName) then
            ALTestSuite.Delete(true);
        TestSuiteMgt.CreateTestSuite(SuiteName);
        ALTestSuite.Get(SuiteName);
        TestSuiteMgt.SelectTestMethodsByRange(ALTestSuite, codeunitFilter);
        Commit();

        TestMethodLine.SetRange("Test Suite", SuiteName);
        if TestMethodLine.FindFirst() then
            Codeunit.Run(testRunnerId, TestMethodLine);

        TestMethodLine.Reset();
        TestMethodLine.SetRange("Test Suite", SuiteName);
        TestMethodLine.SetRange("Line Type", TestMethodLine."Line Type"::"Function");
        if TestMethodLine.FindSet() then
            repeat
                Clear(Line);
                Line.Add('codeunit', TestMethodLine."Test Codeunit");
                Line.Add('method', TestMethodLine.Name);
                Line.Add('result', Format(TestMethodLine.Result));
                Line.Add('error', FullError(TestMethodLine));
                Results.Add(Line);
            until TestMethodLine.Next() = 0;
        Results.WriteTo(Answer);
        exit(Answer);
    end;

    // The whole error text (UTF-16, as Test Suite Mgt. stores it): its GetFullErrorMessage reads only the first line.
    local procedure FullError(var TestMethodLine: Record "Test Method Line"): Text
    var
        ErrorStream: InStream;
        Part: Text;
        All: Text;
        Lf: Text[1];
    begin
        TestMethodLine.CalcFields("Error Message");
        if not TestMethodLine."Error Message".HasValue() then
            exit('');
        Lf[1] := 10;
        TestMethodLine."Error Message".CreateInStream(ErrorStream, TextEncoding::UTF16);
        while not ErrorStream.EOS() do begin
            ErrorStream.ReadText(Part);
            if All <> '' then
                All += Lf;
            All += Part;
        end;
        exit(All);
    end;
}
