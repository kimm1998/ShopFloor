page 50100 "Shop Floor Setup"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Shop Floor Setup";
    InsertAllowed = false;
    DeleteAllowed = false;
    Caption = 'Shop Floor Setup';

    layout
    {
        area(Content)
        {
            group(Numbering)
            {
                Caption = 'Numbering';
                field("Shop Floor Employee Nos."; Rec."Shop Floor Employee Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number series that will be used to assign numbers to shop floor employees.';
                }
                field("Quality Test Nos."; Rec."Quality Test Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number series that will be used to assign numbers to quality tests.';
                }
            }

            group(TimeTracking)
            {
                Caption = 'Time Tracking';
                field("Time Card Rounding Precision"; Rec."Time Card Rounding Precision")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the time unit to which time entries will be rounded (in hours). For example, 0.0166667 rounds to the nearest minute.';
                }
                field("Time Between Shifts"; Rec."Time Between Shifts")
                {
                    ApplicationArea = all;
                }
            }

            group(Production)
            {
                Caption = 'Production';
                field("Default Output UOM"; Rec."Default Output UOM")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default unit of measure for production output reporting.';
                }
                field("Auto Post Output"; Rec."Auto Post Output")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether output quantities should be automatically posted when operators complete operations.';
                }
            }
            group(Posting)
            {

                field("Consumption Journal Batch Name"; Rec."Consumption Journal Batch Name")
                {
                    ToolTip = 'Specifies the value of the Output Journal Template Name field.', Comment = '%';
                }
                field("Output Journal Template Name"; Rec."Output Journal Template Name")
                {
                    ToolTip = 'Specifies the value of the Output Journal Template Name field.', Comment = '%';
                }
            }
            group("Time Sheet")
            {

                field("Auto Clockin on Start Oprtion"; Rec."Auto Clockin on Start Oprtion")
                {
                    ToolTip = 'Specifies the value of the Auto Clock in on Start Operation field.', Comment = '%';
                    Visible = false;
                }
                field("Auto Clockout on Close Time"; Rec."Auto Clockout on Close Time")
                {
                    ToolTip = 'Specifies the value of the Auto Clockout on Close Timesheet field.', Comment = '%';
                    Visible = false;
                }
            }
            group("Quality Test")
            {

                field("Quality Assign Nos."; Rec."Quality Assign Nos.")
                {
                    ToolTip = 'Specifies the value of the Quality Test Nos. field.', Comment = '%';
                }
            }
            group("TimeSheet Setup")
            {
                field("Setup Activity Code"; Rec."Setup Activity Code")
                {
                    ApplicationArea = All;
                }
                field("Production Activity Code"; Rec."Production Activity Code")
                {
                    ApplicationArea = All;
                }
                field("Assembly Activity Code"; Rec."Assembly Activity Code")
                {
                    ApplicationArea = all;
                    Visible = false;
                }
                field("Restrict Emplye To 1 Timesheet"; Rec."Restrict Emplye To 1 Timesheet")
                {
                    ApplicationArea = all;
                }
                field("Operator Activity Code"; Rec."Operator Activity Code")
                {
                    ApplicationArea = all;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenNoSeriesSetup)
            {
                ApplicationArea = All;
                Caption = 'No. Series Setup';
                Image = Setup;
                RunObject = Page "No. Series";
                ToolTip = 'View or edit number series configuration.';
            }
        }
    }


}