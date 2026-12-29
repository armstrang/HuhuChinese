package com.armstrang.xueci

import android.app.Activity
import android.os.Handler
import android.os.Looper
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.ConsumeParams
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.atomic.AtomicInteger

/**
 * 护法: voluntary donations through Google Play Billing. The products are consumable one-time products that unlock
 * nothing; each finished purchase is consumed at once so it can be given again. Nothing is kept here: the app counts
 * donations itself (xc_dn). Off Google Play (the test APK from GitHub) the products are simply not found.
 */
class Donate(private val activity: Activity) : PurchasesUpdatedListener {
    private val main = Handler(Looper.getMainLooper())
    private val client: BillingClient = BillingClient.newBuilder(activity.applicationContext)
        .setListener(this)
        .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
        .build()
    @Volatile
    private var details: Map<String, ProductDetails> = emptyMap()
    private var buying: ((String) -> Unit)? = null

    private var connecting = false
    private var ended = false
    private val waiters = mutableListOf<(Boolean) -> Unit>()

    private fun onMain(block: () -> Unit) {
        if (Looper.myLooper() == Looper.getMainLooper()) block() else main.post(block)
    }

    private fun connect(done: (Boolean) -> Unit) = onMain {
        if (ended) {
            done(false)
            return@onMain
        }
        if (client.isReady) {
            done(true)
            return@onMain
        }
        waiters.add(done)
        if (connecting) return@onMain
        connecting = true
        try {
            client.startConnection(object : BillingClientStateListener {
                override fun onBillingSetupFinished(result: BillingResult) = onMain {
                    val ok = !ended && result.responseCode == BillingClient.BillingResponseCode.OK
                    val pending = waiters.toList()
                    waiters.clear()
                    connecting = false
                    for (w in pending) w(ok)
                }

                override fun onBillingServiceDisconnected() = onMain {
                    connecting = false
                    val pending = waiters.toList()
                    waiters.clear()
                    for (w in pending) w(false)
                    val b = buying
                    buying = null
                    b?.invoke("error")
                }
            })
        } catch (e: Exception) {
            connecting = false
            val pending = waiters.toList()
            waiters.clear()
            for (w in pending) w(false)
        }
    }

    /** {"ok":true,"items":[{"id","price"}],"done":n} (n = earlier purchases finished now), or {"ok":false} */
    fun products(ids: List<String>, done: (String) -> Unit) {
        if (ids.isEmpty()) {
            onMain { done("{\"ok\":false}") }
            return
        }
        connect { ok ->
            if (!ok) {
                done("{\"ok\":false}")
                return@connect
            }
            val params = QueryProductDetailsParams.newBuilder()
                .setProductList(
                    ids.map {
                        QueryProductDetailsParams.Product.newBuilder()
                            .setProductId(it)
                            .setProductType(BillingClient.ProductType.INAPP)
                            .build()
                    },
                )
                .build()
            client.queryProductDetailsAsync(params) { result, found ->
                onMain {
                    if (ended) {
                        done("{\"ok\":false}")
                        return@onMain
                    }
                    val list: List<ProductDetails> =
                        if (result.responseCode == BillingClient.BillingResponseCode.OK) found.productDetailsList else emptyList()
                    details = list.associateBy { it.productId }
                    sweep { n ->
                        val items = JSONArray()
                        for (id in ids) {
                            val pd = details[id] ?: continue
                            val price = pd.oneTimePurchaseOfferDetails?.formattedPrice ?: continue
                            items.put(JSONObject().put("id", id).put("price", price))
                        }
                        done(JSONObject().put("ok", items.length() > 0).put("items", items).put("done", n).toString())
                    }
                }
            }
        }
    }

    /**
     * Run when the app opens (v2.0.8): a payment can go through after the app already answered "error" (the billing
     * connection dropped while Play's payment screen was open). Such a purchase is consumed and counted here, not
     * only the next time the donation sheet is opened, and before Play refunds an unprocessed purchase after 3 days.
     * Off Google Play the connection fails and the answer is 0.
     */
    fun sweepOnOpen(done: (Int) -> Unit) = connect { ok ->
        if (!ok) {
            done(0)
            return@connect
        }
        sweep(done)
    }

    /** purchases finished while the app was away (or still unconsumed): consumed now, counted */
    private fun sweep(done: (Int) -> Unit) {
        val params = QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build()
        client.queryPurchasesAsync(params) { result, purchases ->
            val paid = if (result.responseCode == BillingClient.BillingResponseCode.OK) {
                purchases.filter { it.purchaseState == Purchase.PurchaseState.PURCHASED }
            } else {
                emptyList()
            }
            if (paid.isEmpty()) {
                onMain { done(0) }
                return@queryPurchasesAsync
            }
            val left = AtomicInteger(paid.size)
            val n = AtomicInteger(0)
            for (p in paid) {
                consume(p) { ok ->
                    if (ok) n.incrementAndGet()
                    if (left.decrementAndGet() == 0) onMain { done(n.get()) }
                }
            }
        }
    }

    private fun consume(p: Purchase, done: (Boolean) -> Unit) {
        val params = ConsumeParams.newBuilder().setPurchaseToken(p.purchaseToken).build()
        client.consumeAsync(params) { result, _ -> done(result.responseCode == BillingClient.BillingResponseCode.OK) }
    }

    /** ok | pending | cancel | error */
    fun buy(id: String, done: (String) -> Unit) = connect { ok ->
        val pd = details[id]
        if (!ok || pd == null || buying != null || activity.isFinishing || activity.isDestroyed) {
            done("error")
            return@connect
        }
        val flow = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(pd).build()))
            .build()
        buying = done
        val r = client.launchBillingFlow(activity, flow)
        if (r.responseCode != BillingClient.BillingResponseCode.OK) {
            val b = buying
            buying = null
            b?.invoke("error")
        }
    }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) = onMain {
        val done = buying
        buying = null
        val list = purchases.orEmpty()
        val paid = list.filter { it.purchaseState == Purchase.PurchaseState.PURCHASED }
        when (DonateLogic.next(done != null, result.responseCode, list.size, paid.size)) {
            DonateLogic.Next.LEAVE -> {}
            DonateLogic.Next.PENDING -> done?.invoke("pending")
            DonateLogic.Next.CANCEL -> done?.invoke("cancel")
            DonateLogic.Next.ERROR -> done?.invoke("error")
            DonateLogic.Next.SWEEP -> sweep { done?.invoke(if (it > 0) "ok" else "error") }
            DonateLogic.Next.CONSUME -> {
                val left = AtomicInteger(paid.size)
                val okCount = AtomicInteger(0)
                for (p in paid) {
                    consume(p) { ok ->
                        if (ok) okCount.incrementAndGet()
                        if (left.decrementAndGet() == 0) onMain { done?.invoke(if (okCount.get() > 0) "ok" else "pending") }
                    }
                }
            }
        }
    }

    fun end() = onMain {
        ended = true
        connecting = false
        val pending = waiters.toList()
        waiters.clear()
        for (w in pending) w(false)
        val b = buying
        buying = null
        b?.invoke("error")
        try {
            client.endConnection()
        } catch (_: Exception) {
        }
    }
}

/** What to do with a purchase Google Play reports; apart from the billing client, so it can be tested. */
internal object DonateLogic {
    enum class Next { LEAVE, CONSUME, PENDING, CANCEL, SWEEP, ERROR }

    fun next(waiting: Boolean, code: Int, purchases: Int, paid: Int): Next = when {
        // Nobody waits for the answer (the connection dropped, or a cash payment went through later): it stays unconsumed.
        // The next sweep consumes it and counts it; consumed here, it would be counted nowhere (audit, 29 Dec 2026).
        !waiting -> Next.LEAVE
        code == BillingClient.BillingResponseCode.OK ->
            if (purchases == 0) Next.ERROR else if (paid == 0) Next.PENDING else Next.CONSUME
        code == BillingClient.BillingResponseCode.USER_CANCELED -> Next.CANCEL
        code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED -> Next.SWEEP
        else -> Next.ERROR
    }
}
