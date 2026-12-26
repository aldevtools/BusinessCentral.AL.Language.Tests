// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/moduleinfo/moduleinfo-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 97994 and codeunits 97975, 97976, 97978 below (own objects, no data), test codeunit 97977
// Probe: al-runner issue 10271. A standalone extension was measured first on a local BC on Linux (27.5, 28.5 and 29.0, CI setup of each
//   leg, results identical on all three), then translated here and observed again in the corpus app on the same three versions (identical
//   again); the Expect lines were written by script from that observation.
// Facts: what a ModuleInfo variable holds when no successful NavApp.GetModuleInfo filled it, read for every member, directly ("plain")
//   and inside Codeunit.Run ("codeunit-run": 'ok:<value>' or 'error:<text>|<code>').
//   - Never assigned (also: a return value never assigned, assigned from a never-assigned variable, passed by value or by var and read
//     in the callee), found then Clear, failed lookup then Clear, failed lookup then assigned a never-assigned variable: no error;
//     Name '', Id null, Publisher '', AppVersion and DataVersion 0.0.0.0, PackageId null, Dependencies().Count() 0; on 29 also
//     ContextSensitiveHelpUrl, EULA, Help and PrivacyStatement ''.
//   - A failed lookup (GetModuleInfo of an id that is not installed, with its result used; also the statement form inside a TryFunction,
//     and a failed lookup into a variable that held a found module) leaves a variable whose every member read raises
//     'Unexpected CLR exception thrown.: System.NullReferenceException: Object reference not set to an instance of an object.'
//     That error is not catchable: asserterror does not catch it and Codeunit.Run does not return false, the test ends. It holds for
//     the same variable assigned to another ModuleInfo and for the variable passed by value or by var and read in the callee. So these
//     cells are not tests here (procedures without [Test] at the end of the codeunit); GetLastErrorCode cannot be read for them.
//     The reporter measured the same error on BC 28.4 on-prem, through the test runner and through Codeunit.Run from a web-service session.
//   - Without a member read, a failed-lookup variable can be assigned, passed by value or by var, cleared, overwritten by a found
//     module (assignment or a second, successful lookup into it); none of these raises. A failed lookup into a variable that held a
//     found module returns false.
//   - Control: a found module (the current app) reads its own name, id, publisher, versions, package id and dependency count.
//   Already pinned elsewhere: the result false and the statement-form error of an unknown id (W5ModuleInfo.al, TestNavAppExtended.al),
//   the null app id (PnAModuleInfoNull.al), BC 29 members of a never-assigned variable (ACBc29ModuleNavApp.al).
// BC versions: 27, 28, 29 (members 21 to 24 only on 29). Object ids 97975 to 97978 (table 97994).

table 97994 "LT MIE Arg"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; CaseNo; Integer) { }
        field(2; Result; Text[2048]) { }
    }
    keys
    {
        key(PK; CaseNo) { Clustered = true; }
    }
}

// Runs one case through Codeunit.Run, so a catchable error would come back as Codeunit.Run's false result.
codeunit 97975 "LT MIE Runner"
{
    TableNo = "LT MIE Arg";

    trigger OnRun()
    var
        Cases: Codeunit "LT MIE Cases";
    begin
        Rec.Result := CopyStr(Cases.Run(Rec.CaseNo), 1, MaxStrLen(Rec.Result));
    end;
}

codeunit 97976 "LT MIE Helper"
{
    procedure ViaCodeunitRun(CaseNo: Integer): Text
    var
        Arg: Record "LT MIE Arg";
    begin
        Arg.CaseNo := CaseNo;
        ClearLastError();
        if not Codeunit.Run(Codeunit::"LT MIE Runner", Arg) then
            exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        exit('ok:' + Arg.Result);
    end;

    procedure ViaAssertError(CaseNo: Integer): Text
    var
        Cases: Codeunit "LT MIE Cases";
    begin
        ClearLastError();
        asserterror Cases.Run(CaseNo);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;
}

// Case number = source * 100 + member. Sources: 1 failed lookup, 2 never assigned, 3 found then failed lookup into the same variable,
// 4 found (control), 5 found then Clear, 6 statement form of a failed lookup inside a TryFunction, 7 return value never assigned,
// 8 assigned from a failed-lookup variable, 9 assigned from a never-assigned variable, 10/11 failed-lookup variable passed by value/var
// and read in the callee, 12/13 never-assigned variable passed by value/var and read in the callee, 14 failed lookup then Clear,
// 15 failed lookup then assigned a never-assigned variable. Members: 1 Name, 2 Id, 3 Publisher, 4 AppVersion, 5 DataVersion,
// 6 PackageId, 7 Dependencies().Count(), 21 ContextSensitiveHelpUrl, 22 EULA, 23 Help, 24 PrivacyStatement (21-24 BC 29 and later).
// Cases 99xx are shapes that do not read a member.
codeunit 97978 "LT MIE Cases"
{
    var
        UnknownIdTok: Label '{0D6F1E2A-0000-4000-8000-0000000000AB}', Locked = true;

    procedure Run(CaseNo: Integer): Text
    var
        Info: ModuleInfo;
        Other: ModuleInfo;
    begin
        if CaseNo div 100 = 99 then
            exit(Shape(CaseNo));
        case CaseNo div 100 of
            1:
                if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
            2:
                ;
            3:
                begin
                    LookupFound(Info);
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                end;
            4:
                LookupFound(Info);
            5:
                begin
                    LookupFound(Info);
                    Clear(Info);
                end;
            6:
                if TryStatementForm(Info) then;
            7:
                Info := ReturnUnassigned();
            8:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Other) then;
                    Info := Other;
                end;
            9:
                Info := Other;
            10:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    exit(ReadByValue(Info, CaseNo mod 100));
                end;
            11:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    exit(ReadByVar(Info, CaseNo mod 100));
                end;
            12:
                exit(ReadByValue(Info, CaseNo mod 100));
            13:
                exit(ReadByVar(Info, CaseNo mod 100));
            14:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    Clear(Info);
                end;
            15:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    Info := Other;
                end;
        end;
        exit(Read(Info, CaseNo mod 100));
    end;

    local procedure Shape(CaseNo: Integer): Text
    var
        Info: ModuleInfo;
        Other: ModuleInfo;
        Found: ModuleInfo;
    begin
        case CaseNo of
            9901:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    Other := Info;
                    exit('assigned');
                end;
            9902:
                begin
                    Other := Info;
                    exit('assigned');
                end;
            9903:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    NoReadByValue(Info);
                    exit('passed');
                end;
            9904:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    NoReadByVar(Info);
                    exit('passed');
                end;
            9905:
                begin
                    NoReadByValue(Info);
                    exit('passed');
                end;
            9906:
                begin
                    NoReadByVar(Info);
                    exit('passed');
                end;
            9907:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    LookupFound(Found);
                    Info := Found;
                    exit(Read(Info, 1) + '/' + Read(Info, 2));
                end;
            9908:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    LookupFound(Info);
                    exit(Read(Info, 1) + '/' + Read(Info, 2));
                end;
            9910:
                begin
                    if NavApp.GetModuleInfo(UnknownIdTok, Info) then;
                    Clear(Info);
                    exit('cleared');
                end;
            9912:
                begin
                    LookupFound(Info);
                    exit(Read(Info, 1) + '/' + Read(Info, 2));
                end;
            9913:
                begin
                    LookupFound(Info);
                    exit(Format(NavApp.GetModuleInfo(UnknownIdTok, Info)));
                end;
        end;
        exit('no such case');
    end;

    local procedure LookupFound(var Info: ModuleInfo)
    var
        Current: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Current);
        if not NavApp.GetModuleInfo(Current.Id(), Info) then
            Error('lookup of the current app failed');
    end;

    [TryFunction]
    local procedure TryStatementForm(var Info: ModuleInfo)
    begin
        NavApp.GetModuleInfo(UnknownIdTok, Info);
    end;

    local procedure ReturnUnassigned() Info: ModuleInfo
    begin
    end;

    local procedure NoReadByValue(Info: ModuleInfo)
    begin
    end;

    local procedure NoReadByVar(var Info: ModuleInfo)
    begin
    end;

    local procedure ReadByValue(Info: ModuleInfo; Member: Integer): Text
    begin
        exit(Read(Info, Member));
    end;

    local procedure ReadByVar(var Info: ModuleInfo; Member: Integer): Text
    begin
        exit(Read(Info, Member));
    end;

    // Values of the current app are reported as a relation (the corpus app's name and version change), every other value literally.
    local procedure Read(var Info: ModuleInfo; Member: Integer): Text
    var
        Current: ModuleInfo;
        NullId: Guid;
        G: Guid;
        T: Text;
    begin
        NavApp.GetCurrentModuleInfo(Current);
        case Member of
            1:
                begin
                    T := Info.Name();
                    if (T <> '') and (T = Current.Name()) then
                        exit('current app name');
                    exit(T);
                end;
            2:
                begin
                    G := Info.Id();
                    if G = NullId then
                        exit('null id');
                    if G = Current.Id() then
                        exit('current app id');
                    exit('other id');
                end;
            3:
                begin
                    T := Info.Publisher();
                    if (T <> '') and (T = Current.Publisher()) then
                        exit('current app publisher');
                    exit(T);
                end;
            4:
                begin
                    T := Format(Info.AppVersion());
                    if T = Format(Current.AppVersion()) then
                        exit('current app version');
                    exit(T);
                end;
            5:
                begin
                    T := Format(Info.DataVersion());
                    if T = Format(Current.DataVersion()) then
                        exit('current app data version');
                    exit(T);
                end;
            6:
                begin
                    G := Info.PackageId();
                    if G = NullId then
                        exit('null package id');
                    if G = Current.PackageId() then
                        exit('current app package id');
                    exit('other package id');
                end;
            7:
                begin
                    if (Info.Dependencies().Count() <> 0) and (Info.Dependencies().Count() = Current.Dependencies().Count()) then
                        exit('current app dependency count');
                    exit('dependencies ' + Format(Info.Dependencies().Count()));
                end;
#if BC29PLUS
            21:
                exit('ContextSensitiveHelpUrl=' + Info.ContextSensitiveHelpUrl());
            22:
                exit('EULA=' + Info.EULA());
            23:
                exit('Help=' + Info.Help());
            24:
                exit('PrivacyStatement=' + Info.PrivacyStatement());
#endif
        end;
        exit('no such member');
    end;
}

codeunit 97977 "LT MIE ModuleInfo Empty Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ModuleInfo_Unassigned_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(201));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(201));
        Observer.Observe('Id plain', Cases.Run(202));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(202));
        Observer.Observe('Publisher plain', Cases.Run(203));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(203));
        Observer.Observe('AppVersion plain', Cases.Run(204));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(204));
        Observer.Observe('DataVersion plain', Cases.Run(205));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(205));
        Observer.Observe('PackageId plain', Cases.Run(206));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(206));
        Observer.Observe('Dependencies plain', Cases.Run(207));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(207));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_Success_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(401));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(401));
        Observer.Observe('Id plain', Cases.Run(402));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(402));
        Observer.Observe('Publisher plain', Cases.Run(403));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(403));
        Observer.Observe('AppVersion plain', Cases.Run(404));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(404));
        Observer.Observe('DataVersion plain', Cases.Run(405));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(405));
        Observer.Observe('PackageId plain', Cases.Run(406));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(406));
        Observer.Observe('Dependencies plain', Cases.Run(407));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(407));
        Observer.Expect('Name plain', 'current app name');
        Observer.Expect('Name codeunit-run', 'ok:current app name');
        Observer.Expect('Id plain', 'current app id');
        Observer.Expect('Id codeunit-run', 'ok:current app id');
        Observer.Expect('Publisher plain', 'current app publisher');
        Observer.Expect('Publisher codeunit-run', 'ok:current app publisher');
        Observer.Expect('AppVersion plain', 'current app version');
        Observer.Expect('AppVersion codeunit-run', 'ok:current app version');
        Observer.Expect('DataVersion plain', 'current app data version');
        Observer.Expect('DataVersion codeunit-run', 'ok:current app data version');
        Observer.Expect('PackageId plain', 'current app package id');
        Observer.Expect('PackageId codeunit-run', 'ok:current app package id');
        Observer.Expect('Dependencies plain', 'current app dependency count');
        Observer.Expect('Dependencies codeunit-run', 'ok:current app dependency count');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_Cleared_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(501));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(501));
        Observer.Observe('Id plain', Cases.Run(502));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(502));
        Observer.Observe('Publisher plain', Cases.Run(503));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(503));
        Observer.Observe('AppVersion plain', Cases.Run(504));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(504));
        Observer.Observe('DataVersion plain', Cases.Run(505));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(505));
        Observer.Observe('PackageId plain', Cases.Run(506));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(506));
        Observer.Observe('Dependencies plain', Cases.Run(507));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(507));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_ReturnUnassigned_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(701));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(701));
        Observer.Observe('Id plain', Cases.Run(702));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(702));
        Observer.Observe('Publisher plain', Cases.Run(703));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(703));
        Observer.Observe('AppVersion plain', Cases.Run(704));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(704));
        Observer.Observe('DataVersion plain', Cases.Run(705));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(705));
        Observer.Observe('PackageId plain', Cases.Run(706));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(706));
        Observer.Observe('Dependencies plain', Cases.Run(707));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(707));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_AssignedFromUnassigned_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(901));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(901));
        Observer.Observe('Id plain', Cases.Run(902));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(902));
        Observer.Observe('Publisher plain', Cases.Run(903));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(903));
        Observer.Observe('AppVersion plain', Cases.Run(904));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(904));
        Observer.Observe('DataVersion plain', Cases.Run(905));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(905));
        Observer.Observe('PackageId plain', Cases.Run(906));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(906));
        Observer.Observe('Dependencies plain', Cases.Run(907));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(907));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_ByValueUnassigned_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(1201));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(1201));
        Observer.Observe('Id plain', Cases.Run(1202));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(1202));
        Observer.Observe('Publisher plain', Cases.Run(1203));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(1203));
        Observer.Observe('AppVersion plain', Cases.Run(1204));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(1204));
        Observer.Observe('DataVersion plain', Cases.Run(1205));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(1205));
        Observer.Observe('PackageId plain', Cases.Run(1206));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(1206));
        Observer.Observe('Dependencies plain', Cases.Run(1207));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(1207));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_ByVarUnassigned_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(1301));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(1301));
        Observer.Observe('Id plain', Cases.Run(1302));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(1302));
        Observer.Observe('Publisher plain', Cases.Run(1303));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(1303));
        Observer.Observe('AppVersion plain', Cases.Run(1304));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(1304));
        Observer.Observe('DataVersion plain', Cases.Run(1305));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(1305));
        Observer.Observe('PackageId plain', Cases.Run(1306));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(1306));
        Observer.Observe('Dependencies plain', Cases.Run(1307));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(1307));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_FailedThenCleared_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(1401));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(1401));
        Observer.Observe('Id plain', Cases.Run(1402));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(1402));
        Observer.Observe('Publisher plain', Cases.Run(1403));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(1403));
        Observer.Observe('AppVersion plain', Cases.Run(1404));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(1404));
        Observer.Observe('DataVersion plain', Cases.Run(1405));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(1405));
        Observer.Observe('PackageId plain', Cases.Run(1406));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(1406));
        Observer.Observe('Dependencies plain', Cases.Run(1407));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(1407));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_FailedThenAssignedEmpty_Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('Name plain', Cases.Run(1501));
        Observer.Observe('Name codeunit-run', Helper.ViaCodeunitRun(1501));
        Observer.Observe('Id plain', Cases.Run(1502));
        Observer.Observe('Id codeunit-run', Helper.ViaCodeunitRun(1502));
        Observer.Observe('Publisher plain', Cases.Run(1503));
        Observer.Observe('Publisher codeunit-run', Helper.ViaCodeunitRun(1503));
        Observer.Observe('AppVersion plain', Cases.Run(1504));
        Observer.Observe('AppVersion codeunit-run', Helper.ViaCodeunitRun(1504));
        Observer.Observe('DataVersion plain', Cases.Run(1505));
        Observer.Observe('DataVersion codeunit-run', Helper.ViaCodeunitRun(1505));
        Observer.Observe('PackageId plain', Cases.Run(1506));
        Observer.Observe('PackageId codeunit-run', Helper.ViaCodeunitRun(1506));
        Observer.Observe('Dependencies plain', Cases.Run(1507));
        Observer.Observe('Dependencies codeunit-run', Helper.ViaCodeunitRun(1507));
        Observer.Expect('Name plain', '');
        Observer.Expect('Name codeunit-run', 'ok:');
        Observer.Expect('Id plain', 'null id');
        Observer.Expect('Id codeunit-run', 'ok:null id');
        Observer.Expect('Publisher plain', '');
        Observer.Expect('Publisher codeunit-run', 'ok:');
        Observer.Expect('AppVersion plain', '0.0.0.0');
        Observer.Expect('AppVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('DataVersion plain', '0.0.0.0');
        Observer.Expect('DataVersion codeunit-run', 'ok:0.0.0.0');
        Observer.Expect('PackageId plain', 'null package id');
        Observer.Expect('PackageId codeunit-run', 'ok:null package id');
        Observer.Expect('Dependencies plain', 'dependencies 0');
        Observer.Expect('Dependencies codeunit-run', 'ok:dependencies 0');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_FailedLookup_NoRead_Shapes()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('AssignFailed plain', Cases.Run(9901));
        Observer.Observe('AssignFailed codeunit-run', Helper.ViaCodeunitRun(9901));
        Observer.Observe('AssignUnassigned plain', Cases.Run(9902));
        Observer.Observe('AssignUnassigned codeunit-run', Helper.ViaCodeunitRun(9902));
        Observer.Observe('PassFailedByValue plain', Cases.Run(9903));
        Observer.Observe('PassFailedByValue codeunit-run', Helper.ViaCodeunitRun(9903));
        Observer.Observe('PassFailedByVar plain', Cases.Run(9904));
        Observer.Observe('PassFailedByVar codeunit-run', Helper.ViaCodeunitRun(9904));
        Observer.Observe('PassUnassignedByValue plain', Cases.Run(9905));
        Observer.Observe('PassUnassignedByValue codeunit-run', Helper.ViaCodeunitRun(9905));
        Observer.Observe('PassUnassignedByVar plain', Cases.Run(9906));
        Observer.Observe('PassUnassignedByVar codeunit-run', Helper.ViaCodeunitRun(9906));
        Observer.Observe('FailedThenAssignFound plain', Cases.Run(9907));
        Observer.Observe('FailedThenAssignFound codeunit-run', Helper.ViaCodeunitRun(9907));
        Observer.Observe('FailedThenLookupFound plain', Cases.Run(9908));
        Observer.Observe('FailedThenLookupFound codeunit-run', Helper.ViaCodeunitRun(9908));
        Observer.Observe('FailedThenClear plain', Cases.Run(9910));
        Observer.Observe('FailedThenClear codeunit-run', Helper.ViaCodeunitRun(9910));
        Observer.Observe('UnassignedFilledInCallee plain', Cases.Run(9912));
        Observer.Observe('UnassignedFilledInCallee codeunit-run', Helper.ViaCodeunitRun(9912));
        Observer.Observe('FoundThenFailedResult plain', Cases.Run(9913));
        Observer.Observe('FoundThenFailedResult codeunit-run', Helper.ViaCodeunitRun(9913));
        Observer.Expect('AssignFailed plain', 'assigned');
        Observer.Expect('AssignFailed codeunit-run', 'ok:assigned');
        Observer.Expect('AssignUnassigned plain', 'assigned');
        Observer.Expect('AssignUnassigned codeunit-run', 'ok:assigned');
        Observer.Expect('PassFailedByValue plain', 'passed');
        Observer.Expect('PassFailedByValue codeunit-run', 'ok:passed');
        Observer.Expect('PassFailedByVar plain', 'passed');
        Observer.Expect('PassFailedByVar codeunit-run', 'ok:passed');
        Observer.Expect('PassUnassignedByValue plain', 'passed');
        Observer.Expect('PassUnassignedByValue codeunit-run', 'ok:passed');
        Observer.Expect('PassUnassignedByVar plain', 'passed');
        Observer.Expect('PassUnassignedByVar codeunit-run', 'ok:passed');
        Observer.Expect('FailedThenAssignFound plain', 'current app name/current app id');
        Observer.Expect('FailedThenAssignFound codeunit-run', 'ok:current app name/current app id');
        Observer.Expect('FailedThenLookupFound plain', 'current app name/current app id');
        Observer.Expect('FailedThenLookupFound codeunit-run', 'ok:current app name/current app id');
        Observer.Expect('FailedThenClear plain', 'cleared');
        Observer.Expect('FailedThenClear codeunit-run', 'ok:cleared');
        Observer.Expect('UnassignedFilledInCallee plain', 'current app name/current app id');
        Observer.Expect('UnassignedFilledInCallee codeunit-run', 'ok:current app name/current app id');
        Observer.Expect('FoundThenFailedResult plain', 'No');
        Observer.Expect('FoundThenFailedResult codeunit-run', 'ok:No');
        Observer.Verify();
    end;

#if BC29PLUS

    [Test]
    procedure ModuleInfo_Unassigned_Bc29Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('ContextSensitiveHelpUrl plain', Cases.Run(221));
        Observer.Observe('ContextSensitiveHelpUrl codeunit-run', Helper.ViaCodeunitRun(221));
        Observer.Observe('EULA plain', Cases.Run(222));
        Observer.Observe('EULA codeunit-run', Helper.ViaCodeunitRun(222));
        Observer.Observe('Help plain', Cases.Run(223));
        Observer.Observe('Help codeunit-run', Helper.ViaCodeunitRun(223));
        Observer.Observe('PrivacyStatement plain', Cases.Run(224));
        Observer.Observe('PrivacyStatement codeunit-run', Helper.ViaCodeunitRun(224));
        Observer.Expect('ContextSensitiveHelpUrl plain', 'ContextSensitiveHelpUrl=');
        Observer.Expect('ContextSensitiveHelpUrl codeunit-run', 'ok:ContextSensitiveHelpUrl=');
        Observer.Expect('EULA plain', 'EULA=');
        Observer.Expect('EULA codeunit-run', 'ok:EULA=');
        Observer.Expect('Help plain', 'Help=');
        Observer.Expect('Help codeunit-run', 'ok:Help=');
        Observer.Expect('PrivacyStatement plain', 'PrivacyStatement=');
        Observer.Expect('PrivacyStatement codeunit-run', 'ok:PrivacyStatement=');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_Success_Bc29Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('ContextSensitiveHelpUrl plain', Cases.Run(421));
        Observer.Observe('ContextSensitiveHelpUrl codeunit-run', Helper.ViaCodeunitRun(421));
        Observer.Observe('EULA plain', Cases.Run(422));
        Observer.Observe('EULA codeunit-run', Helper.ViaCodeunitRun(422));
        Observer.Observe('Help plain', Cases.Run(423));
        Observer.Observe('Help codeunit-run', Helper.ViaCodeunitRun(423));
        Observer.Observe('PrivacyStatement plain', Cases.Run(424));
        Observer.Observe('PrivacyStatement codeunit-run', Helper.ViaCodeunitRun(424));
        Observer.Expect('ContextSensitiveHelpUrl plain', 'ContextSensitiveHelpUrl=');
        Observer.Expect('ContextSensitiveHelpUrl codeunit-run', 'ok:ContextSensitiveHelpUrl=');
        Observer.Expect('EULA plain', 'EULA=');
        Observer.Expect('EULA codeunit-run', 'ok:EULA=');
        Observer.Expect('Help plain', 'Help=');
        Observer.Expect('Help codeunit-run', 'ok:Help=');
        Observer.Expect('PrivacyStatement plain', 'PrivacyStatement=');
        Observer.Expect('PrivacyStatement codeunit-run', 'ok:PrivacyStatement=');
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_Cleared_Bc29Members()
    var
        Observer: Codeunit "Probe Observer";
        Cases: Codeunit "LT MIE Cases";
        Helper: Codeunit "LT MIE Helper";
    begin
        Observer.Observe('ContextSensitiveHelpUrl plain', Cases.Run(521));
        Observer.Observe('ContextSensitiveHelpUrl codeunit-run', Helper.ViaCodeunitRun(521));
        Observer.Observe('EULA plain', Cases.Run(522));
        Observer.Observe('EULA codeunit-run', Helper.ViaCodeunitRun(522));
        Observer.Observe('Help plain', Cases.Run(523));
        Observer.Observe('Help codeunit-run', Helper.ViaCodeunitRun(523));
        Observer.Observe('PrivacyStatement plain', Cases.Run(524));
        Observer.Observe('PrivacyStatement codeunit-run', Helper.ViaCodeunitRun(524));
        Observer.Expect('ContextSensitiveHelpUrl plain', 'ContextSensitiveHelpUrl=');
        Observer.Expect('ContextSensitiveHelpUrl codeunit-run', 'ok:ContextSensitiveHelpUrl=');
        Observer.Expect('EULA plain', 'EULA=');
        Observer.Expect('EULA codeunit-run', 'ok:EULA=');
        Observer.Expect('Help plain', 'Help=');
        Observer.Expect('Help codeunit-run', 'ok:Help=');
        Observer.Expect('PrivacyStatement plain', 'PrivacyStatement=');
        Observer.Expect('PrivacyStatement codeunit-run', 'ok:PrivacyStatement=');
        Observer.Verify();
    end;
#endif

    // NOT a test, because it breaks the test (see the file header): a member read on a ModuleInfo variable that holds a failed lookup
    // raises an error that neither asserterror nor Codeunit.Run catches. Each procedure below is the shape as it was measured; the
    // Windows check can run them by adding [Test]. Every one of them ended the test with
    // 'Unexpected CLR exception thrown.: System.NullReferenceException: Object reference not set to an instance of an object.'
    // on BC 27.5, 28.5 and 29.0, for every member (Name, Id, Publisher, AppVersion, DataVersion, PackageId, Dependencies; on 29 also
    // ContextSensitiveHelpUrl, EULA, Help and PrivacyStatement) and every
    // failed-lookup source (1, 3, 6, 8, 10, 11 of "LT MIE Cases").
    procedure ModuleInfo_FailedLookup_ReadName_Plain()
    var
        Info: ModuleInfo;
    begin
        // The reporter's shape (al-runner issue 10271): the read below ends the test.
        if NavApp.GetModuleInfo('{0D6F1E2A-0000-4000-8000-0000000000AB}', Info) then;
        Error('V:[%1]', Info.Name + '|' + Format(IsNullGuid(Info.Id), 0, 9));
    end;

    procedure ModuleInfo_FailedLookup_ReadMember_AssertError()
    var
        Helper: Codeunit "LT MIE Helper";
    begin
        // asserterror does not catch it: the test ends inside ViaAssertError with the error above.
        Helper.ViaAssertError(101);
    end;

    procedure ModuleInfo_FailedLookup_ReadMember_CodeunitRun()
    var
        Helper: Codeunit "LT MIE Helper";
    begin
        // Codeunit.Run does not return false: the error goes through it and ends the test.
        Helper.ViaCodeunitRun(101);
    end;
}
