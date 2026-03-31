page 50131 "Headline RC ShopFloor"
{


    Caption = 'Headline';
    PageType = HeadlinePart;
    RefreshOnActivate = true;

    layout
    {
        area(content)
        {
            group(Control1)
            {
                ShowCaption = false;
                Visible = UserGreetingVisible;
                field(GreetingText; GreetingHeadlines)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Greeting headline';
                    Editable = false;
                }
                field(WorkCenter; WorkCenter)
                {
                    Editable = false;
                    ApplicationArea = all;
                    Visible = false;

                }
                field(StartShiftTime; StartShiftTime)
                {
                    Editable = false;
                    Visible = false;
                    ApplicationArea = all;
                }
                field(EnitreGreeting; EnitreGreeting)
                {
                    ApplicationArea = all;
                    Editable = false;
                    Visible = false;
                }
            }
            group(Control2)
            {
                ShowCaption = false;
                Visible = false;
                field(DocumentationText; RCHeadlinesPageCommon.GetDocumentationText())
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Documentation headline';
                    DrillDown = true;
                    Editable = false;

                    trigger OnDrillDown()
                    begin
                        HyperLink(RCHeadlinesPageCommon.DocumentationUrlTxt());
                    end;
                }
            }
        }
    }


    procedure Refrech()
    begin
        CurrPage.Update();
    end;

    Local procedure GetUserGreetingTextInternal(UserName: Text[80]; CurrentTimeOfDay: Time): Text;
    var
        GreetingTextWithUsername: Text;
        GreetingTextWithoutUsername: Text;
    begin
        case CurrentTimeOfDay of
            000000T .. 105959T:
                begin
                    GreetingTextWithUsername := MorningGreetingWithUsernameTxt;
                    GreetingTextWithoutUsername := MorningGreetingWithoutUsernameTxt;
                end;
            110000T .. 135959T:
                begin
                    GreetingTextWithUsername := NoonGreetingWithUsernameTxt;
                    GreetingTextWithoutUsername := NoonGreetingWithoutUsernameTxt;
                end;
            140000T .. 185959T:
                begin
                    GreetingTextWithUsername := AfternoonGreetingWithUsernameTxt;
                    GreetingTextWithoutUsername := AfternoonGreetingWithoutUsernameTxt;
                end;
            190000T .. 235959T:
                begin
                    GreetingTextWithUsername := EveningGreetingWithUsernameTxt;
                    GreetingTextWithoutUsername := EveningGreetingWithoutUsernameTxt;
                end;
        end;
        if (UserName = '') or (DelChr(UserName, '=') = '') then
            exit(GreetingTextWithoutUsername);

        GreetingTextWithUsername := StrSubstNo(GreetingTextWithUsername, UserName);
        exit(GreetingTextWithUsername);
    end;

    var
        MorningGreetingWithUsernameTxt: Label 'Good morning, %1!', Comment = 'Displayed between 00:00 and 10:59. %1 is the user name.';
        NoonGreetingWithUsernameTxt: Label 'Hi, %1!', Comment = 'Displayed between 11:00 and 13:59. %1 is the user name.';
        AfternoonGreetingWithUsernameTxt: Label 'Good afternoon, %1!', Comment = 'Displayed between 14:00 and 18:59. %1 is the user name.';
        EveningGreetingWithUsernameTxt: Label 'Good evening, %1!', Comment = 'Displayed between 19:00 and 23:59. %1 is the user name.';

        MorningGreetingWithoutUsernameTxt: Label 'Good morning!', Comment = 'Displayed between 00:00 and 10:59.';
        NoonGreetingWithoutUsernameTxt: Label 'Hi!', Comment = 'Displayed between 11:00 and 13:59.';
        AfternoonGreetingWithoutUsernameTxt: Label 'Good afternoon!', Comment = 'Displayed between 14:00 and 18:59.';
        EveningGreetingWithoutUsernameTxt: Label 'Good evening!', Comment = 'Displayed between 19:00 and 23:59.';
        GreetingHeadlines: text;

    trigger OnOpenPage()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        AssemblyWorkersLines: Record "Assembly Workers Lines";
        TodayTime: DateTime;
        ShopEmployeeName: text;
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then;
        if ShopFloorEmployee."Active Employee user" <> '' then
            if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then
                ShopEmployeeName := ShopFloorEmployee1.Name
            else
                ShopEmployeeName := ShopFloorEmployee.Name;
        TodayTime := CreateDateTime(Today, 0T);
        AssemblyWorkersLines.Reset();
        AssemblyWorkersLines.SetFilter("Start Time", '>%1', TodayTime);
        if AssemblyWorkersLines.FindFirst() then
            StartShiftTime := StrSubstNo(StartShiftTimeLabel, Format(DT2Time(AssemblyWorkersLines."Start Time"), 0, '<Hours12>:<Minutes> <AM/PM>'))
        else
            StartShiftTime := NotStartShiftTimeLabel;
        WorkCenter := StrSubstNo(WorkCenterLabel, ShopFloorEmployee."Work Center No.");
        GreetingHeadlines := GetUserGreetingTextInternal(ShopEmployeeName, Time());
        RCHeadlinesPageCommon.HeadlineOnOpenPage(Page::"Headline RC Accountant");
        DefaultFieldsVisible := RCHeadlinesPageCommon.AreDefaultFieldsVisible();
        UserGreetingVisible := RCHeadlinesPageCommon.IsUserGreetingVisible();
        EnitreGreeting := StrSubstNo(EnitreGreetingLable, GreetingHeadlines, StartShiftTime);
    end;

    trigger OnAfterGetCurrRecord()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        AssemblyWorkersLines: Record "Assembly Workers Lines";
        TodayTime: DateTime;
        ShopEmployeeName: text;
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then;
        if ShopFloorEmployee."Active Employee user" <> '' then
            if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then
                ShopEmployeeName := ShopFloorEmployee1.Name
            else
                ShopEmployeeName := ShopFloorEmployee.Name;
        TodayTime := CreateDateTime(Today, 0T);
        AssemblyWorkersLines.Reset();
        AssemblyWorkersLines.SetFilter("Start Time", '>%1', TodayTime);
        if AssemblyWorkersLines.FindFirst() then
            StartShiftTime := StrSubstNo(StartShiftTimeLabel, Format(DT2Time(AssemblyWorkersLines."Start Time"), 0, '<Hours12>:<Minutes> <AM/PM>'))
        else
            StartShiftTime := NotStartShiftTimeLabel;
        WorkCenter := StrSubstNo(WorkCenterLabel, ShopFloorEmployee."Work Center No.");
        GreetingHeadlines := GetUserGreetingTextInternal(ShopEmployeeName, Time());
        RCHeadlinesPageCommon.HeadlineOnOpenPage(Page::"Headline RC Accountant");
        DefaultFieldsVisible := RCHeadlinesPageCommon.AreDefaultFieldsVisible();
        UserGreetingVisible := RCHeadlinesPageCommon.IsUserGreetingVisible();
        EnitreGreeting := StrSubstNo(EnitreGreetingLable, GreetingHeadlines, StartShiftTime);
        CurrPage.Update();
    end;

    var
        RCHeadlinesPageCommon: Codeunit "RC Headlines Page Common";

        DefaultFieldsVisible: Boolean;
        UserGreetingVisible: Boolean;
        WorkCenter: text;
        WorkCenterLabel: label 'You''re Assigned to WorkCenter : %1.';
        StartShiftTime: text;
        StartShiftTimeLabel: label 'Your Shift Strated at : %1.';
        NotStartShiftTimeLabel: label 'Your Shift didn''t Strat yet';
        EnitreGreeting: text;
        EnitreGreetingLable: Label '%1 %2';
}

