# kilohinta (Nim)

Compare grocery offers by price per kilo (kilohinta, EUR/kg). Pack sizes differ (450 g vs 500 g coffee bags are the classic Finnish example), so the shelf price alone does not tell you which offer is cheaper.

```nim
import kilohinta

let ranked = compareOffers(@[
  Offer(name: "Coffee A", price: 6.00, grams: 500),
  Offer(name: "Coffee B", price: parsePrice("5,49"), grams: parseWeightGrams("450 g")),
  Offer(name: "Coffee C", price: 11.00, grams: parseWeightGrams("1 kg"))])
for row in ranked:
  echo row.name, ": ", formatEurPerKilo(row.pricePerKilo)
# Coffee C: 11,00 €/kg
# Coffee A: 12,00 €/kg
# Coffee B: 12,20 €/kg
```

Install: `nimble install kilohinta`

Live calculator: [Kahvi Tarjous kilohintalaskuri](https://kahvitarjous.com/kahvin-kilohinta/)

Maintainer: Kahvi Tarjous <support@kahvitarjous.com>. MIT license.
