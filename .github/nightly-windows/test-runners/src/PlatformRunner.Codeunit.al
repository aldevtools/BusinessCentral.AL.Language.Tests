namespace ALLanguage.Nightly;

using System.Reflection;
using System.TestTools.TestRunner;

/// <summary>
/// Stands in for the platform's own test runner (TestRunnerHub, BC 28 and later), which the Linux legs use and BcContainerHelper
/// cannot: runs the test codeunit of the line with the isolation of its RequiredTestIsolation property.
/// The AL Test Tool runs the "Test Runner Id" of its suite once per test codeunit, all in one session, so the codeunits of one call
/// keep their order and their session whatever their isolation is.
/// </summary>
codeunit 97957 "LT Nightly Platform Runner"
{
    TableNo = "Test Method Line";

    trigger OnRun()
    var
        CodeunitMetadata: Record "CodeUnit Metadata";
    begin
        CodeunitMetadata.Get(Rec."Test Codeunit");
        case CodeunitMetadata.RequiredTestIsolation of
            CodeunitMetadata.RequiredTestIsolation::Disabled:
                Codeunit.Run(Codeunit::"Test Runner - Isol. Disabled", Rec);
            CodeunitMetadata.RequiredTestIsolation::Function:
                Codeunit.Run(Codeunit::"LT Nightly Isol. Function", Rec);
            // None, also for a codeunit without the property: Microsoft's test tool runs them together with Codeunit.
            CodeunitMetadata.RequiredTestIsolation::None, CodeunitMetadata.RequiredTestIsolation::Codeunit:
                Codeunit.Run(Codeunit::"Test Runner - Isol. Codeunit", Rec);
            else
                Error('Test codeunit %1: RequiredTestIsolation = %2 has no test runner.', Rec."Test Codeunit", CodeunitMetadata.RequiredTestIsolation);
        end;
    end;
}
