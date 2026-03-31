page 50143 "Quality Test Result Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    SourceTable = "Quality Test Result Header";
    Caption = 'Quality Test Card';
    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the number of the quality test.';
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the production order number.';
                }
                field("Production Order Description"; Rec."Production Order Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order description.';
                    Editable = false;
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the operation number.';
                }
                field("Operation Description"; Rec."Operation Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation description.';
                    Editable = false;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the item number.';
                }
                field("Item Description"; Rec."Item Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item description.';
                    Editable = false;
                }
                field("Serial NO."; Rec."Serial NO.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the value of the Serial NO. field.', Comment = '%';
                }
                field("Work Center No."; Rec."Work Center No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the work center number.';
                }
                field("Frequency %"; Rec."Frequency %")
                {
                    Editable = false;
                    ApplicationArea = all;
                }
                field("Test required"; Rec."Test required")
                {
                    Editable = false;
                    ApplicationArea = all;
                }

            }
            group(Testing)
            {
                Visible = false;
                Caption = 'Testing';
                field("Test Date"; Rec."Test Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the test date.';
                }
                field("Test Start Time"; Rec."Test Start Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the test start time.';
                }
                field("Test End Time"; Rec."Test End Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the test end time.';
                }
                field("Tested By"; Rec."Tested By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who performed the test.';
                }
                field("Supervisor"; Rec."Supervisor")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the supervisor.';
                }
            }
            group(Results)
            {
                Visible = false;
                Caption = 'Results';
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the quality test.';
                }
                field("Overall Result"; Rec."Overall Result")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the overall result of the quality test.';
                }
                field("Total Tests"; Rec."Total Tests")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total number of tests.';
                }
                field("Passed Tests"; Rec."Passed Tests")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of passed tests.';
                }
                field("Failed Tests"; Rec."Failed Tests")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of failed tests.';
                }
                field("Approved By"; Rec."Approved By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who approved the test results.';
                }
                field("Approval Date"; Rec."Approval Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the approval date.';
                }
            }
            group(Comments)
            {
                Caption = 'Comments';
                field(Comment; Rec.Comments)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies any comments about the quality test.';
                    MultiLine = true;
                }
            }
            part(TestLines; "Quality Test Results")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
                Caption = 'Test Results';
            }
        }
    }

    actions
    {
        area(Processing)
        {
           
        }
    }
}