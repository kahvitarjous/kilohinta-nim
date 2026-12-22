## Kilohinta: compare grocery offers by price per kilo (EUR/kg).
##
## Pack sizes differ (450 g vs 500 g coffee bags are the classic Finnish
## example), so shelf price alone does not say which offer is cheaper.
## Live calculator: https://kahvitarjous.com/kahvin-kilohinta/

import std/[algorithm, strutils]

type
  Offer* = object
    name*: string
    price*: float  ## shelf price in euros
    grams*: float  ## pack weight in grams
  RankedOffer* = object
    name*: string
    price*: float
    grams*: float
    pricePerKilo*: float  ## EUR per kilogram

proc parsePrice*(text: string): float =
  ## Parse a Finnish shelf price like "5,49 EUR" or "6.00" to euros.
  let cleaned = text.strip().replace("EUR", "").replace("\u20ac", "")
    .replace(" ", "").replace(",", ".")
  result = parseFloat(cleaned)
  if result < 0:
    raise newException(ValueError, "Price must not be negative.")

proc parseWeightGrams*(text: string): float =
  ## Parse a pack weight like "500 g", "1 kg" or "0,45 kg" to grams.
  var cleaned = text.strip().toLowerAscii().replace(" ", "").replace(",", ".")
  if cleaned.endsWith("kg"):
    result = parseFloat(cleaned[0 ..< cleaned.len - 2]) * 1000.0
  elif cleaned.endsWith("g"):
    result = parseFloat(cleaned[0 ..< cleaned.len - 1])
  else:
    result = parseFloat(cleaned)
  if result <= 0:
    raise newException(ValueError, "Weight must be positive.")

proc pricePerKilo*(price, grams: float): float =
  ## EUR per kilogram for a pack price and weight in grams.
  if price < 0:
    raise newException(ValueError, "Price must not be negative.")
  if grams <= 0:
    raise newException(ValueError, "Weight must be positive.")
  price / (grams / 1000.0)

proc compareOffers*(offers: seq[Offer]): seq[RankedOffer] =
  ## Rank offers cheapest EUR/kg first.
  result = @[]
  for offer in offers:
    result.add RankedOffer(name: offer.name, price: offer.price,
      grams: offer.grams, pricePerKilo: pricePerKilo(offer.price, offer.grams))
  result.sort(proc(a, b: RankedOffer): int = cmp(a.pricePerKilo, b.pricePerKilo))

proc formatEurPerKilo*(value: float): string =
  ## Format as Finnish "12,20 EUR/kg" with a decimal comma.
  formatFloat(value, ffDecimal, 2).replace(".", ",") & " \u20ac/kg"

when isMainModule:
  let ranked = compareOffers(@[
    Offer(name: "Coffee A", price: 6.00, grams: 500),
    Offer(name: "Coffee B", price: parsePrice("5,49"), grams: parseWeightGrams("450 g")),
    Offer(name: "Coffee C", price: 11.00, grams: parseWeightGrams("1 kg"))])
  for row in ranked:
    echo row.name, ": ", formatEurPerKilo(row.pricePerKilo)
