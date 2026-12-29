package com.armstrang.xueci

import com.armstrang.xueci.DonateLogic.Next
import org.junit.Assert.assertEquals
import org.junit.Test

/** The codes are BillingClient.BillingResponseCode's: OK 0, USER_CANCELED 1, ITEM_ALREADY_OWNED 7, ERROR 6. */
class DonateLogicTest {
    @Test
    fun aPaymentNobodyWaitsForIsLeftToTheSweepThatCountsIt() {
        assertEquals(Next.LEAVE, DonateLogic.next(waiting = false, code = 0, purchases = 1, paid = 1))
        assertEquals(Next.LEAVE, DonateLogic.next(waiting = false, code = 6, purchases = 0, paid = 0))
    }

    @Test
    fun aPaymentWaitedForIsConsumedAndAnswered() {
        assertEquals(Next.CONSUME, DonateLogic.next(true, 0, 1, 1))
        assertEquals(Next.PENDING, DonateLogic.next(true, 0, 1, 0))
        assertEquals(Next.ERROR, DonateLogic.next(true, 0, 0, 0))
        assertEquals(Next.CANCEL, DonateLogic.next(true, 1, 0, 0))
        assertEquals(Next.SWEEP, DonateLogic.next(true, 7, 0, 0))
        assertEquals(Next.ERROR, DonateLogic.next(true, 6, 0, 0))
    }
}
