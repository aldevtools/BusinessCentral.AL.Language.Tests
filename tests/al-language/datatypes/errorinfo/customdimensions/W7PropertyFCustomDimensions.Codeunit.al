// Batch 7 probes: Mark, MarkedOnly, Ascending, FilterGroup, WorkDate, UseRequestPage and ErrorInfo members as assignments and as calls. Observe only.
codeunit 57039 "W7 Property F CustomDimensions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ErrorInfo_CustomDimensionsAssignmentAndCall()
    var
        Observer: Codeunit "Probe Observer";
        Info: ErrorInfo;
        Dimensions: Dictionary of [Text, Text];
        Back: Dictionary of [Text, Text];
    begin
        Dimensions.Add('k', 'v');
        Info.CustomDimensions := Dimensions;
        Back := Info.CustomDimensions();
        Observer.Observe('count as call', Format(Back.Count()));
        Observer.Observe('value as call', Back.Get('k'));
        Info.CustomDimensions(Back);
        Observer.Observe('count as property', Format(Info.CustomDimensions.Count()));
        Observer.Expect('count as call', '1');
        Observer.Expect('value as call', 'v');
        Observer.Expect('count as property', '1');
        Observer.Verify();
    end;
}
