# Agio Fit integrations

Ways to use [Agio Fit](https://agiofit.org/) with commercial platforms.

| Platform | What it does | Status |
|---|---|---|
| [Shopify](shopify/) | Shows the measurements of a garment on its product page, with a file to download and a button to find your own size. No app to install | Table and file tested on one temporary store. Button not yet tested on a store |

## Why a separate repository

The [Agio Fit data model](https://github.com/agiofit/agiofit) does not depend on any vendor.
Integrations with a vendor's product do, so they are kept here. Nothing in this repository is part
of the specification, and no shop has to use it to publish a Cut Profile.

## What every integration here respects

- **Garments only.** It publishes the measurements of a garment. It never asks shoppers for their
  own.
- **No size worked out by the shop.** The comparison with a Fit Profile happens where the person
  keeps it. The shop does not see the profile, and neither does this project.
- **Nothing sent elsewhere.** No server of ours and no tracking. The product page makes no request
  to another site. A shopper who presses the button leaves for agiofit.org, and only then.
- **Names from the published schema.** Measurement names are checked against it on every change.

## Checks

```sh
pip install jsonschema
python check.py

gem install liquid -v 5.14.1
ruby shopify/render_test.rb
```

`check.py` downloads the published schema from agiofit.org. The second test renders the recipe with
the template engine that Shopify publishes. Neither needs a Shopify account.

## Contributing

Sign off your commits (`git commit -s`). Contributions are accepted under the licence below, with
no CLA. Do not send measurements of real people, yours included: the examples are invented and must
stay that way.

## Licence

Apache 2.0, see `LICENSE`. Agio Fit is not affiliated with the platforms named here, and their
names belong to their owners.
