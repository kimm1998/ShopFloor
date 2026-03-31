page 50110 "Quality Test List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Quality Test";
    Caption = 'Quality Tests';
    CardPageId = "Quality Test Card";
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Test Code"; Rec."Test Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the code for the quality test.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the quality test.';
                }
                field("Test Type"; Rec."Test Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this is a Pass/Fail or Measured test.';
                }
                field("Mandatory"; Rec."Mandatory")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this test is mandatory when assigned.';
                }
                field("Min Value"; Rec."Min Value")
                {
                    ToolTip = 'Specifies the minimum acceptable value for measured tests.';
                }
                field("Max Value"; Rec."Max Value")
                {
                    ToolTip = 'Specifies the maximum acceptable value for measured tests.';
                }
                field("Frequency %"; Rec."Frequency %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how often this test should be performed (100% = always).';
                }
            }
        }
        area(FactBoxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action(ManageAssignments)
            {
                ApplicationArea = All;
                Caption = 'Manage Assignments';
                Image = Link;
                ToolTip = 'Manage where this test should be applied.';
            }
        }
    }
}