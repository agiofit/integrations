# Garment measurements on a Shopify product page

A block of code to paste into your theme. It adds a button to find one's size, a table with the
measurements of the garment for each size, and a link to download them as a
[Cut Profile](https://agiofit.org/).

<img src="screenshot.png" width="360" alt="The block on a phone: the button Find my size with the Agio Fit logo, then the table with collar, shoulders, chest, waist and sleeve for sizes 39 to 42, each with a line that says where it is measured, then a link to download the measurements.">

- **Your customers** see how big the garment is, and where each measurement is taken. They can
  compare it with a shirt they already own.
- **The button** opens agiofit.org in a new tab, with this garment already in it. There your
  customers open their Fit Profile, or type their measurements, and get a size with the reasons.
  Then they come back to your page and choose it. Your shop is not told their measurements or the
  answer.
- **The file** is for applications that read Agio Fit.
- **There is no app to install.** The code has no script, asks your customers nothing, and your
  page contacts no other site.

## Before you start

You need the garment itself and a tape measure. The
[Cut Profile builder](https://agiofit.org/builder/cut-profile/) says where to put the tape, and
gives you the file. To try the recipe first, use [`example-shirt.json`](example-shirt.json).

Work on a copy of your theme: **Online Store**, then the menu of your theme, then **Duplicate**.

## Set it up once

**1. Create the field that holds the file.** In your Shopify admin:

1. Go to **Settings**, then **Metafields and metaobjects**, then **Products**.
2. Add a definition. Name it `Agio Fit Cut Profile`.
3. Check that the namespace and key are exactly `custom.agio_fit_cut_profile`.
4. Choose the type **JSON**, with a single value.
5. Turn on the **Storefronts** access. Without it the page cannot read the field.
6. Save.

**2. Add the code to the product page.**

1. Go to **Online Store** and click **Edit theme**.
2. In the menu at the top, choose **Products**, then your product template.
3. In the product information section, click **Add block** and choose **Custom Liquid**.
4. Open [`agio-fit.liquid`](agio-fit.liquid), copy the whole file with the copy button above the
   code, and paste it into the block.
5. Drag the block where you want it, for example right under the sizes. Save.

If you use more than one product template, repeat this step for each of them.

## For each product

1. Open the product and find **Agio Fit Cut Profile** among its metafields.
2. Open the file with a text editor, copy everything and paste it into the field. Save.
3. Look at the product page.

A product with an empty field shows nothing, so you can start with one garment.

If your file has an `availability` entry, take it out before pasting. Your stock changes every day
and the file does not.

## Good to know

- **Languages.** The table is in Italian or French when your store is, and in English otherwise.
- **Units.** Centimetres or inches, as in your file. If a file mixes them, each cell says which.
- **Your own measurement names.** Names that start with `x_` stay in the file and are not shown in
  the table.
- **One-off garments.** When the file has one size only, as for second-hand clothes, the button says
  *Will it fit me?* and the answer is about that garment, zone by zone.
- **What the button hands over.** Only the garment, the same data as the file. It travels after the
  `#` of the address, a part that browsers do not send to any server. The new tab is not told which
  shop it came from.
- **The first answer takes a moment.** agiofit.org downloads about 6 MB the first time, because
  the comparison runs on the customer's own device.
- **No button.** Change `show_button = true` to `false` near the top of the code.
- **No download link.** Change `show_file = true` to `false` in the same place. Applications then
  no longer find the measurements on your page.
- **Updates.** The code you pasted does not update itself. Its date is in the first lines: compare
  it with the one here, and paste the new version over the old one.
- **To remove it,** delete the block. The field and its content stay in your products.

## If nothing appears

- The field is empty for that product, or its key is not `custom.agio_fit_cut_profile`.
- The **Storefronts** access is off.
- The product uses a template without the block.

## What has been tested

On 27 December 2026, on a temporary Shopify store with the Horizon theme, in English, with
Chromium at phone and desktop size: the table was right, and the downloaded file held the same data
as the original.

The button was tested on the same day with the page drawn by Shopify's template engine outside
Shopify, in English, Italian and French.

**Not tested yet:** the button on a Shopify store, other themes, Safari, a store in Italian or
French, and these instructions followed by hand by a shop. If you try it, please
[tell us what went wrong](https://github.com/agiofit/integrations/issues).

The name of the field is a choice of this recipe. The Agio Fit specification does not say how a
program finds a Cut Profile in a web page, so please do not build on that name.
