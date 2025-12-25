*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_02. "Class Under Test

    METHODS:
      setup,

      "Test methods
      test_1  FOR TESTING,
      test_2  FOR TESTING,
      test_3  FOR TESTING,
      test_4  FOR TESTING,
      test_5  FOR TESTING,
      test_6  FOR TESTING,
      test_7  FOR TESTING,
      test_8  FOR TESTING,
      test_9  FOR TESTING,
      test_10 FOR TESTING,
      test_11 FOR TESTING.
ENDCLASS.


CLASS lcl_test IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_1.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 11
                                  iv_to   = 22 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 11 ) ) ( CONV #( 22 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 11
                                  iv_to   = 22 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 11 ) ) ( CONV #( 22 ) ) ) ).
  ENDMETHOD.

  METHOD test_2.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 95
                                  iv_to   = 115 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 99 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 95
                                  iv_to   = 115 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 99 ) ) ( CONV #( 111 ) ) ) ).
  ENDMETHOD.

  METHOD test_3.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 998
                                  iv_to   = 1012 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 1010 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 998
                                  iv_to   = 1012 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 999 ) ) ( CONV #( 1010 ) ) ) ).
  ENDMETHOD.

  METHOD test_4.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 1188511880
                                  iv_to   = 1188511890 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 1188511885 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 1188511880
                                  iv_to   = 1188511890 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 1188511885 ) ) ) ).
  ENDMETHOD.

  METHOD test_5.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 222220
                                  iv_to   = 222224 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 222222 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 222220
                                  iv_to   = 222224 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 222222 ) ) ) ).
  ENDMETHOD.

  METHOD test_6.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 1698522
                                  iv_to   = 1698528 )
       exp = VALUE zcl_a2025_base=>tt_big_int(  ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 1698522
                                  iv_to   = 1698528 )
       exp = VALUE zcl_a2025_base=>tt_big_int(  ) ).
  ENDMETHOD.

  METHOD test_7.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 446443
                                  iv_to   = 446449 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 446446 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 446443
                                  iv_to   = 446449 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 446446 ) ) ) ).
  ENDMETHOD.

  METHOD test_8.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 38593856
                                  iv_to   = 38593862 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 38593859 ) ) ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 38593856
                                  iv_to   = 38593862 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 38593859 ) ) ) ).
  ENDMETHOD.

  METHOD test_9.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 565653
                                  iv_to   = 565659 )
       exp = VALUE zcl_a2025_base=>tt_big_int(  ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 565653
                                  iv_to   = 565659 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 565656 ) ) ) ).
  ENDMETHOD.

  METHOD test_10.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles(  iv_from = 824824821
                                   iv_to   = 824824827 )
       exp = VALUE zcl_a2025_base=>tt_big_int(  ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats(  iv_from = 824824821
                                   iv_to   = 824824827 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 824824824 ) ) ) ).
  ENDMETHOD.

  METHOD test_11.
    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_doubles( iv_from = 2121212118
                                  iv_to   = 2121212124 )
       exp = VALUE zcl_a2025_base=>tt_big_int(  ) ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_repeats( iv_from = 2121212118
                                  iv_to   = 2121212124 )
       exp = VALUE zcl_a2025_base=>tt_big_int( ( CONV #( 2121212121 ) ) ) ).
  ENDMETHOD.
ENDCLASS.
